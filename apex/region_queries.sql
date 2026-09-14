-- ============================================================================
-- Copy-paste SQL sources for each APEX region named in BUILD_GUIDE.md.
-- All bind variables are APEX page items (:P1_..., :P2_...). Every query
-- reads from the /sql/05_reporting_views.sql views — never a hospital DB
-- LINK directly — so page render time is unaffected by DB LINK health.
-- ============================================================================

-- 1) Page 1 — Network KPI row (Cards region, vw_network_summary)
SELECT * FROM vw_network_summary;

-- 1b) Page 1 — Network KPI row, week-over-week delta variant
SELECT
    qualified_cluster_count, hospital_count, occupancy_rate, er_avg_wait_min,
    admissions, readmission_30d_rate,
    occupancy_rate - LAG(occupancy_rate) OVER (ORDER BY wk) AS occupancy_delta
FROM (
    SELECT 1 AS wk, * FROM vw_network_summary  -- current
    -- UNION ALL a 7-day-lagged equivalent computed over bi_fact_hospital_daily
    -- for the prior week once historical volume supports it; the prototype's
    -- deltas illustrate the target shape.
);

-- 2) Page 1 — Cluster grid (Cards region, with a stored per-cluster hue so
--    every page paints the same cluster in the same color)
SELECT
    k.*,
    CASE MOD(ROW_NUMBER() OVER (ORDER BY k.hospital_count DESC), 4)
      WHEN 1 THEN '#2a78d6'   -- blue
      WHEN 2 THEN '#eb6834'   -- orange
      WHEN 3 THEN '#1baf7a'   -- aqua
      ELSE        '#eda100'  -- yellow
    END AS cluster_hue
FROM vw_cluster_kpi_latest k
ORDER BY k.hospital_count DESC;

-- 2b) Page 1 card sub-region — 14-day sparkline for one cluster
--     (bind :CLUSTER_ID from the parent Cards row)
SELECT kpi_date, occupancy_rate
FROM   vw_cluster_trend_daily
WHERE  cluster_id = :CLUSTER_ID
AND    kpi_date >= TRUNC(SYSDATE) - 13
ORDER BY kpi_date;

-- 3) Page 2 — Cluster tab strip (List region entries)
SELECT cluster_id, cluster_name, hospital_count FROM vw_cluster_active ORDER BY hospital_count DESC;

-- 4) Page 2 — Trend chart, occupancy series (P2_METRIC = 'OCC')
SELECT kpi_date, occupancy_rate AS series_value
FROM   vw_cluster_trend_daily
WHERE  cluster_id = :P2_CLUSTER_ID
AND    kpi_date >= TRUNC(SYSDATE) - CASE :P1_RANGE WHEN '30' THEN 29 WHEN '90' THEN 89 ELSE 6 END
ORDER BY kpi_date;

-- 4b) Page 2 — Trend chart, admissions series (P2_METRIC = 'ADM')
SELECT kpi_date, admissions AS series_value
FROM   vw_cluster_trend_daily
WHERE  cluster_id = :P2_CLUSTER_ID
AND    kpi_date >= TRUNC(SYSDATE) - CASE :P1_RANGE WHEN '30' THEN 29 WHEN '90' THEN 89 ELSE 6 END
ORDER BY kpi_date;

-- 5) Page 2 — Cluster snapshot (single row)
SELECT * FROM vw_cluster_kpi_latest WHERE cluster_id = :P2_CLUSTER_ID;

-- 6) Page 2 — Hospital breakdown Interactive Grid
SELECT
    hospital_id, hospital_code, hospital_name, bed_capacity,
    occupancy_rate, er_avg_wait_min, admissions, discharges,
    patient_satisfaction, incident_count, critical_incident_count, hospital_status
FROM vw_cluster_hospital_breakdown
WHERE cluster_id = :P2_CLUSTER_ID
ORDER BY
    DECODE(hospital_status,'CRITICAL',1,'SERIOUS',2,'WARNING',3,'GOOD',4),
    occupancy_rate DESC;

-- 7) Page 2 — Cross-cluster comparison bar chart (same hue mapping as §2)
SELECT
    k.cluster_id, k.cluster_name, k.occupancy_rate,
    CASE MOD(ROW_NUMBER() OVER (ORDER BY k.hospital_count DESC), 4)
      WHEN 1 THEN '#2a78d6' WHEN 2 THEN '#eb6834' WHEN 3 THEN '#1baf7a' ELSE '#eda100'
    END AS cluster_hue
FROM vw_cluster_kpi_latest k
ORDER BY k.hospital_count DESC;

-- 8) Page 3 — Hospital directory Interactive Report
SELECT h.hospital_id, h.hospital_code, h.hospital_name, c.cluster_name, c.region,
       h.bed_capacity, h.status, h.db_link_name, h.go_live_date
FROM   bi_hospital h JOIN bi_cluster c ON c.cluster_id = h.cluster_id
ORDER BY c.cluster_name, h.hospital_name;

-- 9) Page 9 — Watch list (sub-threshold clusters)
SELECT * FROM vw_cluster_watchlist;

-- 10) Page 10 — Data freshness / ETL log
SELECT l.run_date, h.hospital_code, h.hospital_name, l.status, l.rows_loaded,
       l.error_message, l.started_at, l.finished_at,
       ROUND((CAST(l.finished_at AS DATE) - CAST(l.started_at AS DATE)) * 86400) AS duration_secs
FROM   bi_etl_log l JOIN bi_hospital h ON h.hospital_id = l.hospital_id
WHERE  l.run_date = TRUNC(SYSDATE) - 1
ORDER BY l.status DESC, h.hospital_name;
