-- ============================================================================
-- OASIS Cluster Intelligence — Consolidated BI Schema
-- Run in the target reporting schema (e.g. OASIS_BI) that the APEX workspace
-- points to. This schema is the single database Oracle APEX queries; it never
-- queries hospital databases directly at page-render time (see docs/ARCHITECTURE.md).
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Dimension: hospital cluster (region / network group)
-- ---------------------------------------------------------------------------
CREATE TABLE bi_cluster (
    cluster_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cluster_code    VARCHAR2(20)  NOT NULL UNIQUE,
    cluster_name    VARCHAR2(120) NOT NULL,
    region          VARCHAR2(120),
    min_group_size  NUMBER DEFAULT 5 NOT NULL,   -- clusters below this size are excluded from BI rollups
    created_date    DATE DEFAULT SYSDATE NOT NULL
);

COMMENT ON TABLE bi_cluster IS 'Hospital network groupings. A cluster only surfaces in reporting once it has >= min_group_size ACTIVE hospitals (see vw_cluster_qualified).';

-- ---------------------------------------------------------------------------
-- Dimension: hospital (one row per source Oracle database)
-- ---------------------------------------------------------------------------
CREATE TABLE bi_hospital (
    hospital_id     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    hospital_code   VARCHAR2(20)  NOT NULL UNIQUE,
    hospital_name   VARCHAR2(150) NOT NULL,
    cluster_id      NUMBER NOT NULL REFERENCES bi_cluster(cluster_id),
    db_link_name    VARCHAR2(128) NOT NULL,   -- e.g. HOSP_CMB01_LINK, points at the hospital's own OASIS DB
    source_schema   VARCHAR2(30)  NOT NULL,   -- schema on the remote DB the link resolves against
    bed_capacity    NUMBER,
    latitude        NUMBER(9,6),
    longitude       NUMBER(9,6),
    go_live_date    DATE,
    status          VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL
                    CHECK (status IN ('ACTIVE','INACTIVE','ONBOARDING')),
    CONSTRAINT uq_hospital_dblink UNIQUE (db_link_name)
);

CREATE INDEX ix_hospital_cluster ON bi_hospital(cluster_id);

COMMENT ON TABLE bi_hospital IS 'Registry of every hospital-local Oracle database in the estate, and the DB LINK the ETL job uses to reach it.';
COMMENT ON COLUMN bi_hospital.db_link_name IS 'DB LINK name in this schema, e.g. HOSP_CMB01_LINK — see 02_dblinks_template.sql.';

-- ---------------------------------------------------------------------------
-- Fact: one row per hospital per day, populated by PKG_OASIS_CLUSTER_ETL
-- ---------------------------------------------------------------------------
CREATE TABLE bi_fact_hospital_daily (
    hospital_id             NUMBER NOT NULL REFERENCES bi_hospital(hospital_id),
    kpi_date                DATE   NOT NULL,
    occupied_beds           NUMBER,
    available_beds          NUMBER,
    occupancy_rate          NUMBER(5,2),
    er_visits               NUMBER,
    er_avg_wait_min         NUMBER(6,1),
    admissions              NUMBER,
    discharges              NUMBER,
    avg_los_days            NUMBER(6,2),
    surgeries_count         NUMBER,
    readmission_30d_rate    NUMBER(5,2),
    patient_satisfaction    NUMBER(3,2),   -- 0.00 - 5.00
    revenue_amt             NUMBER(14,2),
    revenue_currency        VARCHAR2(3) DEFAULT 'USD',
    staff_on_duty           NUMBER,
    staff_utilization_rate  NUMBER(5,2),
    incident_count          NUMBER,
    critical_incident_count NUMBER,
    load_ts                 TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT pk_fact_hospital_daily PRIMARY KEY (hospital_id, kpi_date)
);

CREATE INDEX ix_fact_date ON bi_fact_hospital_daily(kpi_date);

COMMENT ON TABLE bi_fact_hospital_daily IS 'Nightly consolidated snapshot pulled from each hospital OASIS DB over its DB LINK. Grain: hospital x day. All APEX cluster dashboards read from this table via the views in 05_reporting_views.sql, never live over a DB LINK.';

-- ---------------------------------------------------------------------------
-- ETL run log
-- ---------------------------------------------------------------------------
CREATE TABLE bi_etl_log (
    log_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    run_date     DATE NOT NULL,
    hospital_id  NUMBER REFERENCES bi_hospital(hospital_id),
    status       VARCHAR2(20) NOT NULL CHECK (status IN ('SUCCESS','FAILURE','SKIPPED')),
    rows_loaded  NUMBER,
    error_message VARCHAR2(4000),
    started_at   TIMESTAMP NOT NULL,
    finished_at  TIMESTAMP
);

CREATE INDEX ix_etl_log_run ON bi_etl_log(run_date, status);

COMMENT ON TABLE bi_etl_log IS 'One row per hospital per ETL run; drives the APEX "Data Freshness / DB Link Health" admin page.';
