-- ============================================================================
-- Sample / demo data — lets a developer stand up the APEX app and see real
-- cluster dashboards on day one, before any hospital DB LINK is wired up.
-- Mirrors the numbers used in the dashboard prototype artifact so screenshots
-- and the live app agree. Safe to delete once real DB LINKS are online —
-- nothing here is referenced by the ETL package.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Clusters (4 qualified at >=5 hospitals, 2 sub-threshold watch-list clusters)
-- ---------------------------------------------------------------------------
INSERT INTO bi_cluster (cluster_code, cluster_name, region, min_group_size) VALUES ('COASTAL',   'Coastal Metro Cluster',    'Coastal Metro Region', 5);
INSERT INTO bi_cluster (cluster_code, cluster_name, region, min_group_size) VALUES ('HIGHLANDS', 'Central Highlands Cluster','Central Highlands Region', 5);
INSERT INTO bi_cluster (cluster_code, cluster_name, region, min_group_size) VALUES ('EASTERN',   'Eastern Valley Cluster',   'Eastern Valley Region', 5);
INSERT INTO bi_cluster (cluster_code, cluster_name, region, min_group_size) VALUES ('NORTHERN',  'Northern Frontier Cluster','Northern Frontier Region', 5);
INSERT INTO bi_cluster (cluster_code, cluster_name, region, min_group_size) VALUES ('RIVERSIDE', 'Riverside Cluster',        'Riverside Region', 5);
INSERT INTO bi_cluster (cluster_code, cluster_name, region, min_group_size) VALUES ('ISLAND',    'Island Health Cluster',    'Island Region', 5);

-- ---------------------------------------------------------------------------
-- Hospitals — hospital_code, name, cluster, bed_capacity, target occupancy %,
-- target ER wait (min), target satisfaction (/5), target incidents(24h)
-- (targets are only used by the generator block below, not stored)
-- ---------------------------------------------------------------------------
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CMB-01','St. Helena Bayview',         cluster_id, 'HOSP_CMB01_LINK', 'OASIS', 420, 'ACTIVE' FROM bi_cluster WHERE cluster_code='COASTAL';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CMB-02','Port Aurelia General',       cluster_id, 'HOSP_CMB02_LINK', 'OASIS', 610, 'ACTIVE' FROM bi_cluster WHERE cluster_code='COASTAL';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CMB-03','Marlowe Coastal Medical',    cluster_id, 'HOSP_CMB03_LINK', 'OASIS', 350, 'ACTIVE' FROM bi_cluster WHERE cluster_code='COASTAL';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CMB-04','Tidehaven Regional',         cluster_id, 'HOSP_CMB04_LINK', 'OASIS', 500, 'ACTIVE' FROM bi_cluster WHERE cluster_code='COASTAL';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CMB-05','Cape Verrick Hospital',      cluster_id, 'HOSP_CMB05_LINK', 'OASIS', 280, 'ACTIVE' FROM bi_cluster WHERE cluster_code='COASTAL';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CMB-06','Saltmarsh Community',        cluster_id, 'HOSP_CMB06_LINK', 'OASIS', 190, 'ACTIVE' FROM bi_cluster WHERE cluster_code='COASTAL';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CMB-07','Anchor Point Medical Center',cluster_id, 'HOSP_CMB07_LINK', 'OASIS', 460, 'ACTIVE' FROM bi_cluster WHERE cluster_code='COASTAL';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CMB-08','Bluewater Children''s',      cluster_id, 'HOSP_CMB08_LINK', 'OASIS', 220, 'ACTIVE' FROM bi_cluster WHERE cluster_code='COASTAL';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CMB-09','Coral Reach General',        cluster_id, 'HOSP_CMB09_LINK', 'OASIS', 340, 'ACTIVE' FROM bi_cluster WHERE cluster_code='COASTAL';

INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CHL-01','Highland Ridge General', cluster_id, 'HOSP_CHL01_LINK', 'OASIS', 380, 'ACTIVE' FROM bi_cluster WHERE cluster_code='HIGHLANDS';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CHL-02','Cedarfall Regional',      cluster_id, 'HOSP_CHL02_LINK', 'OASIS', 300, 'ACTIVE' FROM bi_cluster WHERE cluster_code='HIGHLANDS';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CHL-03','Pinecrest Community',     cluster_id, 'HOSP_CHL03_LINK', 'OASIS', 150, 'ACTIVE' FROM bi_cluster WHERE cluster_code='HIGHLANDS';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CHL-04','Stonebrook Medical',      cluster_id, 'HOSP_CHL04_LINK', 'OASIS', 260, 'ACTIVE' FROM bi_cluster WHERE cluster_code='HIGHLANDS';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CHL-05','Timberline Hospital',     cluster_id, 'HOSP_CHL05_LINK', 'OASIS', 210, 'ACTIVE' FROM bi_cluster WHERE cluster_code='HIGHLANDS';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CHL-06','Windmere General',        cluster_id, 'HOSP_CHL06_LINK', 'OASIS', 330, 'ACTIVE' FROM bi_cluster WHERE cluster_code='HIGHLANDS';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'CHL-07','Ashcombe Rural Health',   cluster_id, 'HOSP_CHL07_LINK', 'OASIS', 120, 'ACTIVE' FROM bi_cluster WHERE cluster_code='HIGHLANDS';

INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'EVL-01','Valleyforge Medical Center', cluster_id, 'HOSP_EVL01_LINK', 'OASIS', 520, 'ACTIVE' FROM bi_cluster WHERE cluster_code='EASTERN';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'EVL-02','Riverbend General',          cluster_id, 'HOSP_EVL02_LINK', 'OASIS', 400, 'ACTIVE' FROM bi_cluster WHERE cluster_code='EASTERN';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'EVL-03','Sundown Regional',           cluster_id, 'HOSP_EVL03_LINK', 'OASIS', 310, 'ACTIVE' FROM bi_cluster WHERE cluster_code='EASTERN';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'EVL-04','Harvest Plains Hospital',    cluster_id, 'HOSP_EVL04_LINK', 'OASIS', 280, 'ACTIVE' FROM bi_cluster WHERE cluster_code='EASTERN';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'EVL-05','Millbrook Community',        cluster_id, 'HOSP_EVL05_LINK', 'OASIS', 190, 'ACTIVE' FROM bi_cluster WHERE cluster_code='EASTERN';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'EVL-06','Eastgate Medical',           cluster_id, 'HOSP_EVL06_LINK', 'OASIS', 360, 'ACTIVE' FROM bi_cluster WHERE cluster_code='EASTERN';

INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'NFR-01','Frontier Basecamp General', cluster_id, 'HOSP_NFR01_LINK', 'OASIS', 180, 'ACTIVE' FROM bi_cluster WHERE cluster_code='NORTHERN';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'NFR-02','Whitepeak Regional',        cluster_id, 'HOSP_NFR02_LINK', 'OASIS', 150, 'ACTIVE' FROM bi_cluster WHERE cluster_code='NORTHERN';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'NFR-03','Silverlake Community',      cluster_id, 'HOSP_NFR03_LINK', 'OASIS', 120, 'ACTIVE' FROM bi_cluster WHERE cluster_code='NORTHERN';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'NFR-04','Northwatch Hospital',       cluster_id, 'HOSP_NFR04_LINK', 'OASIS', 200, 'ACTIVE' FROM bi_cluster WHERE cluster_code='NORTHERN';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'NFR-05','Aurora Point Medical',      cluster_id, 'HOSP_NFR05_LINK', 'OASIS', 140, 'ACTIVE' FROM bi_cluster WHERE cluster_code='NORTHERN';

-- Sub-threshold clusters — deliberately below 5 hospitals, to exercise the watch-list view
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'RVS-01','Riverside Community', cluster_id, 'HOSP_RVS01_LINK', 'OASIS', 160, 'ACTIVE' FROM bi_cluster WHERE cluster_code='RIVERSIDE';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'RVS-02','Riverside North',      cluster_id, 'HOSP_RVS02_LINK', 'OASIS', 140, 'ACTIVE' FROM bi_cluster WHERE cluster_code='RIVERSIDE';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'RVS-03','Riverside South',      cluster_id, 'HOSP_RVS03_LINK', 'OASIS', 130, 'ACTIVE' FROM bi_cluster WHERE cluster_code='RIVERSIDE';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'ISL-01','Island Health East', cluster_id, 'HOSP_ISL01_LINK', 'OASIS', 110, 'ACTIVE' FROM bi_cluster WHERE cluster_code='ISLAND';
INSERT INTO bi_hospital (hospital_code, hospital_name, cluster_id, db_link_name, source_schema, bed_capacity, status)
SELECT 'ISL-02','Island Health West', cluster_id, 'HOSP_ISL02_LINK', 'OASIS', 95,  'ACTIVE' FROM bi_cluster WHERE cluster_code='ISLAND';

COMMIT;

-- ---------------------------------------------------------------------------
-- 14 days of bi_fact_hospital_daily per hospital, generated around a target
-- occupancy/ER-wait/satisfaction/incident profile per hospital so the demo
-- app's numbers land close to the ones shown in the dashboard prototype.
-- Deterministic jitter (DBMS_RANDOM seeded per hospital) keeps re-runs stable
-- enough to eyeball, without needing 378 hand-typed rows.
-- ---------------------------------------------------------------------------
DECLARE
    TYPE t_target IS RECORD (code VARCHAR2(20), occ NUMBER, er NUMBER, sat NUMBER, inc NUMBER);
    TYPE t_targets IS TABLE OF t_target;
    targets t_targets := t_targets(
        t_target('CMB-01',92,48,4.0,1), t_target('CMB-02',89,44,4.1,1), t_target('CMB-03',84,35,4.3,0),
        t_target('CMB-04',95,61,3.6,1), t_target('CMB-05',78,29,4.4,0), t_target('CMB-06',81,33,4.5,0),
        t_target('CMB-07',90,46,3.9,0), t_target('CMB-08',83,38,4.6,0), t_target('CMB-09',91,43,4.0,0),
        t_target('CHL-01',82,36,4.4,1), t_target('CHL-02',77,30,4.6,0), t_target('CHL-03',74,26,4.7,0),
        t_target('CHL-04',81,34,4.5,0), t_target('CHL-05',79,31,4.5,0), t_target('CHL-06',83,38,4.3,0),
        t_target('CHL-07',77,32,4.6,0),
        t_target('EVL-01',96,64,3.5,2), t_target('EVL-02',93,58,3.7,1), t_target('EVL-03',88,47,4.0,1),
        t_target('EVL-04',90,50,3.9,1), t_target('EVL-05',86,44,4.2,0), t_target('EVL-06',93,49,3.9,0),
        t_target('NFR-01',76,29,4.5,0), t_target('NFR-02',71,24,4.7,0), t_target('NFR-03',73,26,4.6,0),
        t_target('NFR-04',78,30,4.5,0), t_target('NFR-05',72,26,4.7,0),
        t_target('RVS-01',70,25,4.5,0), t_target('RVS-02',68,22,4.6,0), t_target('RVS-03',73,27,4.4,0),
        t_target('ISL-01',65,20,4.6,0), t_target('ISL-02',69,23,4.5,0)
    );
    v_hospital_id bi_hospital.hospital_id%TYPE;
    v_beds        bi_hospital.bed_capacity%TYPE;
    v_occ         NUMBER; v_occ_beds NUMBER; v_avail NUMBER;
BEGIN
    FOR i IN 1 .. targets.COUNT LOOP
        SELECT hospital_id, bed_capacity INTO v_hospital_id, v_beds
        FROM bi_hospital WHERE hospital_code = targets(i).code;

        DBMS_RANDOM.SEED(v_hospital_id);

        FOR d IN REVERSE 0 .. 13 LOOP
            v_occ      := GREATEST(30, LEAST(99, targets(i).occ + ROUND(DBMS_RANDOM.VALUE(-2.5,2.5))));
            v_occ_beds := ROUND(v_beds * v_occ / 100);
            v_avail    := v_beds - v_occ_beds;

            INSERT INTO bi_fact_hospital_daily (
                hospital_id, kpi_date, occupied_beds, available_beds, occupancy_rate,
                er_visits, er_avg_wait_min, admissions, discharges, avg_los_days,
                surgeries_count, readmission_30d_rate, patient_satisfaction, revenue_amt,
                revenue_currency, staff_on_duty, staff_utilization_rate, incident_count,
                critical_incident_count
            ) VALUES (
                v_hospital_id, TRUNC(SYSDATE) - d, v_occ_beds, v_avail, v_occ,
                ROUND(v_beds * 0.35) + ROUND(DBMS_RANDOM.VALUE(-8,8)),
                GREATEST(8, targets(i).er + ROUND(DBMS_RANDOM.VALUE(-4,4))),
                ROUND(v_beds * 0.09) + ROUND(DBMS_RANDOM.VALUE(-4,4)),
                ROUND(v_beds * 0.085) + ROUND(DBMS_RANDOM.VALUE(-4,4)),
                ROUND(3.2 + DBMS_RANDOM.VALUE(-0.4,0.6), 2),
                ROUND(v_beds * 0.02) + ROUND(DBMS_RANDOM.VALUE(0,3)),
                ROUND(GREATEST(4, 6 + (v_occ-80)/4 + DBMS_RANDOM.VALUE(-1,1)), 1),
                ROUND(LEAST(5, GREATEST(2.5, targets(i).sat + DBMS_RANDOM.VALUE(-0.15,0.15))), 2),
                ROUND(v_beds * 1450 + DBMS_RANDOM.VALUE(-15000,15000), 2),
                'USD',
                ROUND(v_beds * 0.42) + ROUND(DBMS_RANDOM.VALUE(-3,3)),
                ROUND(LEAST(99, GREATEST(55, 70 + (v_occ-80)/3 + DBMS_RANDOM.VALUE(-3,3))), 1),
                GREATEST(0, targets(i).inc + ROUND(DBMS_RANDOM.VALUE(-1,1))),
                CASE WHEN targets(i).inc >= 2 AND DBMS_RANDOM.VALUE > 0.5 THEN 1 ELSE 0 END
            );
        END LOOP;
    END LOOP;
    COMMIT;
END;
/
