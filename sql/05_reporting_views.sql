-- ============================================================================
-- Reporting views — every one of these is a drop-in SQL source for an APEX
-- region. They all filter through vw_cluster_qualified so the 5-hospital
-- rule is enforced once, not re-implemented per chart.
-- Mirrored, region-by-region, in apex/region_queries.sql.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- vw_cluster_kpi_latest — one row per qualified cluster, most recent day.
-- Powers: Page 1 KPI cards / gauges, cluster grid.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_cluster_kpi_latest AS
WITH latest AS (
    SELECT MAX(kpi_date) AS d FROM bi_fact_hospital_daily
),
agg AS (
    SELECT
        h.cluster_id,
        COUNT(DISTINCT h.hospital_id)                       AS hospital_count,
        ROUND(AVG(f.occupancy_rate), 1)                     AS occupancy_rate,
        ROUND(AVG(f.er_avg_wait_min), 0)                     AS er_avg_wait_min,
        SUM(f.admissions)                                    AS admissions,
        ROUND(AVG(f.readmission_30d_rate), 1)                AS readmission_30d_rate,
        ROUND(AVG(f.patient_satisfaction), 2)                AS patient_satisfaction,
        SUM(f.incident_count)                                 AS incident_count,
        SUM(f.critical_incident_count)                        AS critical_incident_count,
        SUM(f.revenue_amt)                                    AS revenue_amt
    FROM bi_hospital h
    JOIN bi_fact_hospital_daily f ON f.hospital_id = h.hospital_id
    JOIN latest l ON f.kpi_date = l.d
    WHERE h.status = 'ACTIVE'
    GROUP BY h.cluster_id
)
SELECT
    q.cluster_id, q.cluster_code, q.cluster_name, q.region, q.hospital_count,
    a.occupancy_rate, a.er_avg_wait_min, a.admissions, a.readmission_30d_rate,
    a.patient_satisfaction, a.incident_count, a.critical_incident_count, a.revenue_amt,
    CASE
      WHEN a.occupancy_rate >= 95 OR a.er_avg_wait_min >= 60 OR a.critical_incident_count >= 2 THEN 'CRITICAL'
      WHEN a.occupancy_rate >= 90 OR a.er_avg_wait_min >= 45 OR a.incident_count >= 3          THEN 'SERIOUS'
      WHEN a.occupancy_rate >= 85 OR a.er_avg_wait_min >= 32 OR a.incident_count >= 1          THEN 'WARNING'
      ELSE 'GOOD'
    END AS cluster_status
FROM vw_cluster_active q
JOIN agg a ON a.cluster_id = q.cluster_id;

-- ---------------------------------------------------------------------------
-- vw_cluster_trend_daily — cluster x day, last 90 days.
-- Powers: Page 1 sparklines, Page 2 trend chart (occupancy / admissions).
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_cluster_trend_daily AS
SELECT
    h.cluster_id,
    f.kpi_date,
    ROUND(AVG(f.occupancy_rate), 1)      AS occupancy_rate,
    SUM(f.admissions)                     AS admissions,
    ROUND(AVG(f.er_avg_wait_min), 0)      AS er_avg_wait_min
FROM bi_hospital h
JOIN bi_fact_hospital_daily f ON f.hospital_id = h.hospital_id
WHERE h.status = 'ACTIVE'
AND   f.kpi_date >= TRUNC(SYSDATE) - 90
AND   h.cluster_id IN (SELECT cluster_id FROM vw_cluster_active)
GROUP BY h.cluster_id, f.kpi_date;

-- ---------------------------------------------------------------------------
-- vw_cluster_hospital_breakdown — hospital-level rows within qualified
-- clusters only, most recent day, with the same status thresholds as the
-- cluster roll-up so a hospital's chip and its cluster's chip agree.
-- Powers: Page 2 interactive grid / drill-down table.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_cluster_hospital_breakdown AS
WITH latest AS (
    SELECT MAX(kpi_date) AS d FROM bi_fact_hospital_daily
)
SELECT
    h.cluster_id, c.cluster_name,
    h.hospital_id, h.hospital_code, h.hospital_name, h.bed_capacity,
    f.occupancy_rate, f.er_avg_wait_min, f.admissions, f.discharges,
    f.patient_satisfaction, f.incident_count, f.critical_incident_count,
    CASE
      WHEN f.occupancy_rate >= 95 OR f.er_avg_wait_min >= 60 OR f.critical_incident_count >= 2 THEN 'CRITICAL'
      WHEN f.occupancy_rate >= 90 OR f.er_avg_wait_min >= 45 OR f.incident_count >= 2          THEN 'SERIOUS'
      WHEN f.occupancy_rate >= 85 OR f.er_avg_wait_min >= 32 OR f.incident_count >= 1          THEN 'WARNING'
      ELSE 'GOOD'
    END AS hospital_status
FROM bi_hospital h
JOIN bi_cluster c ON c.cluster_id = h.cluster_id
JOIN bi_fact_hospital_daily f ON f.hospital_id = h.hospital_id
JOIN latest l ON f.kpi_date = l.d
WHERE h.status = 'ACTIVE'
AND   h.cluster_id IN (SELECT cluster_id FROM vw_cluster_active);

-- ---------------------------------------------------------------------------
-- vw_network_summary — single row, network-wide totals across qualified
-- clusters only. Powers: Page 1 hero KPI row.
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_network_summary AS
SELECT
    COUNT(*)                                   AS qualified_cluster_count,
    SUM(hospital_count)                        AS hospital_count,
    ROUND(SUM(occupancy_rate * hospital_count) / NULLIF(SUM(hospital_count),0), 1) AS occupancy_rate,
    ROUND(SUM(er_avg_wait_min * hospital_count) / NULLIF(SUM(hospital_count),0), 0) AS er_avg_wait_min,
    SUM(admissions)                             AS admissions,
    ROUND(SUM(readmission_30d_rate * hospital_count) / NULLIF(SUM(hospital_count),0), 1) AS readmission_30d_rate,
    SUM(incident_count)                         AS incident_count
FROM vw_cluster_kpi_latest;
