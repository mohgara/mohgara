-- ============================================================================
-- PKG_OASIS_CLUSTER_ETL
-- Pulls one day's KPI summary from every ACTIVE hospital's local OASIS
-- Oracle database over its registered DB LINK, and lands it in
-- bi_fact_hospital_daily. Designed to be run nightly by DBMS_SCHEDULER
-- (see bottom of this file) with per-hospital fault isolation: one
-- unreachable hospital DB must never abort the whole cluster refresh.
--
-- Contract each hospital site must publish on its own OASIS DB:
--   a view named V_OASIS_DAILY_KPI(kpi_date, occupied_beds, available_beds,
--   er_visits, er_avg_wait_min, admissions, discharges, avg_los_days,
--   surgeries_count, readmission_30d_rate, patient_satisfaction, revenue_amt,
--   revenue_currency, staff_on_duty, staff_utilization_rate, incident_count,
--   critical_incident_count) — one row per calendar day. This keeps the
-- distributed query to a single narrow row instead of joining raw
-- transactional tables across a DB LINK.
-- ============================================================================

CREATE OR REPLACE PACKAGE pkg_oasis_cluster_etl AS

    -- Refresh every ACTIVE hospital for p_run_date (default: yesterday).
    -- Never raises — failures are isolated per hospital and written to bi_etl_log.
    PROCEDURE refresh_all(p_run_date DATE DEFAULT TRUNC(SYSDATE) - 1);

    -- Refresh a single hospital. Raises on failure so callers (e.g. an APEX
    -- "retry" button on the admin page) can surface the error directly.
    PROCEDURE refresh_hospital(p_hospital_id NUMBER, p_run_date DATE);

    -- Recompute hospital_count / is_qualified for every cluster. Cheap; safe
    -- to call after refresh_all or whenever bi_hospital changes.
    PROCEDURE refresh_cluster_qualification;

END pkg_oasis_cluster_etl;
/

CREATE OR REPLACE PACKAGE BODY pkg_oasis_cluster_etl AS

    PROCEDURE log_run(
        p_run_date DATE, p_hospital_id NUMBER, p_status VARCHAR2,
        p_rows NUMBER, p_error VARCHAR2, p_started TIMESTAMP
    ) IS
        PRAGMA AUTONOMOUS_TRANSACTION;
    BEGIN
        INSERT INTO bi_etl_log (run_date, hospital_id, status, rows_loaded, error_message, started_at, finished_at)
        VALUES (p_run_date, p_hospital_id, p_status, p_rows, p_error, p_started, SYSTIMESTAMP);
        COMMIT;
    END log_run;

    PROCEDURE refresh_hospital(p_hospital_id NUMBER, p_run_date DATE) IS
        v_link      bi_hospital.db_link_name%TYPE;
        v_sql       VARCHAR2(4000);
        v_started   TIMESTAMP := SYSTIMESTAMP;
        v_rows      NUMBER := 0;
    BEGIN
        SELECT db_link_name INTO v_link
        FROM   bi_hospital
        WHERE  hospital_id = p_hospital_id
        AND    status = 'ACTIVE';

        -- db_link_name is operator-maintained (bi_hospital, not end-user input),
        -- but it still flows into dynamic SQL — validate it's a plain identifier
        -- before concatenation so a corrupted registry row can't inject SQL.
        DBMS_ASSERT.SIMPLE_SQL_NAME(v_link);

        v_sql := 'MERGE INTO bi_fact_hospital_daily tgt
                   USING (SELECT :p_hosp_id AS hospital_id, r.* FROM v_oasis_daily_kpi@' || v_link || ' r
                          WHERE r.kpi_date = :p_run_date) src
                   ON (tgt.hospital_id = src.hospital_id AND tgt.kpi_date = src.kpi_date)
                   WHEN MATCHED THEN UPDATE SET
                     occupied_beds = src.occupied_beds, available_beds = src.available_beds,
                     occupancy_rate = ROUND(src.occupied_beds / NULLIF(src.occupied_beds + src.available_beds,0) * 100, 2),
                     er_visits = src.er_visits, er_avg_wait_min = src.er_avg_wait_min,
                     admissions = src.admissions, discharges = src.discharges, avg_los_days = src.avg_los_days,
                     surgeries_count = src.surgeries_count, readmission_30d_rate = src.readmission_30d_rate,
                     patient_satisfaction = src.patient_satisfaction, revenue_amt = src.revenue_amt,
                     revenue_currency = src.revenue_currency, staff_on_duty = src.staff_on_duty,
                     staff_utilization_rate = src.staff_utilization_rate, incident_count = src.incident_count,
                     critical_incident_count = src.critical_incident_count, load_ts = SYSTIMESTAMP
                   WHEN NOT MATCHED THEN INSERT (
                     hospital_id, kpi_date, occupied_beds, available_beds, occupancy_rate,
                     er_visits, er_avg_wait_min, admissions, discharges, avg_los_days,
                     surgeries_count, readmission_30d_rate, patient_satisfaction, revenue_amt,
                     revenue_currency, staff_on_duty, staff_utilization_rate, incident_count,
                     critical_incident_count, load_ts)
                   VALUES (
                     src.hospital_id, src.kpi_date, src.occupied_beds, src.available_beds,
                     ROUND(src.occupied_beds / NULLIF(src.occupied_beds + src.available_beds,0) * 100, 2),
                     src.er_visits, src.er_avg_wait_min, src.admissions, src.discharges, src.avg_los_days,
                     src.surgeries_count, src.readmission_30d_rate, src.patient_satisfaction, src.revenue_amt,
                     src.revenue_currency, src.staff_on_duty, src.staff_utilization_rate, src.incident_count,
                     src.critical_incident_count, SYSTIMESTAMP)';

        EXECUTE IMMEDIATE v_sql USING p_hospital_id, p_run_date, p_hospital_id, p_run_date;
        v_rows := SQL%ROWCOUNT;

        log_run(p_run_date, p_hospital_id, 'SUCCESS', v_rows, NULL, v_started);
    EXCEPTION
        WHEN OTHERS THEN
            log_run(p_run_date, p_hospital_id, 'FAILURE', 0, SQLERRM, v_started);
            RAISE;
    END refresh_hospital;

    PROCEDURE refresh_all(p_run_date DATE DEFAULT TRUNC(SYSDATE) - 1) IS
    BEGIN
        FOR h IN (SELECT hospital_id FROM bi_hospital WHERE status = 'ACTIVE') LOOP
            BEGIN
                refresh_hospital(h.hospital_id, p_run_date);
            EXCEPTION
                -- per-hospital isolation: one dead DB LINK must not block the rest
                WHEN OTHERS THEN
                    NULL; -- already logged as FAILURE inside refresh_hospital
            END;
        END LOOP;

        refresh_cluster_qualification;
    END refresh_all;

    PROCEDURE refresh_cluster_qualification IS
    BEGIN
        -- vw_cluster_qualified is a live view (COUNT over bi_hospital), so
        -- there is nothing to materialize here today; the procedure exists as
        -- the single call site to extend into a materialized-view refresh
        -- (DBMS_MVIEW.REFRESH) if cluster counts move to an MV for performance
        -- once the hospital count grows large.
        NULL;
    END refresh_cluster_qualification;

END pkg_oasis_cluster_etl;
/

-- ----------------------------------------------------------------------------
-- Nightly schedule: 02:00 server time, well after hospital end-of-day close
-- ----------------------------------------------------------------------------
BEGIN
    DBMS_SCHEDULER.CREATE_JOB(
        job_name        => 'OASIS_CLUSTER_ETL_NIGHTLY',
        job_type        => 'PLSQL_BLOCK',
        job_action      => 'BEGIN pkg_oasis_cluster_etl.refresh_all; END;',
        start_date      => TRUNC(SYSDATE) + 2/24,
        repeat_interval => 'FREQ=DAILY; BYHOUR=2; BYMINUTE=0',
        enabled         => TRUE,
        comments        => 'Nightly pull of bi_fact_hospital_daily from every ACTIVE hospital OASIS DB.'
    );
END;
/
