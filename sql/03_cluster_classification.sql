-- ============================================================================
-- Cluster qualification logic
-- A cluster is "qualified" (shown as its own group in every dashboard) only
-- once it has 5 or more ACTIVE hospitals — bi_cluster.min_group_size makes the
-- threshold configurable per cluster, defaulting to 5 as requested.
-- Sub-threshold clusters still exist in the registry (for onboarding /
-- forecasting) but are excluded from KPI rollups and surfaced only in the
-- APEX "Watch List" region — see apex/BUILD_GUIDE.md, Page 10.
-- ============================================================================

CREATE OR REPLACE VIEW vw_cluster_qualified AS
SELECT
    c.cluster_id,
    c.cluster_code,
    c.cluster_name,
    c.region,
    c.min_group_size,
    COUNT(h.hospital_id)                              AS hospital_count,
    CASE WHEN COUNT(h.hospital_id) >= c.min_group_size
         THEN 'Y' ELSE 'N' END                         AS is_qualified
FROM bi_cluster c
LEFT JOIN bi_hospital h
       ON h.cluster_id = c.cluster_id
      AND h.status     = 'ACTIVE'
GROUP BY c.cluster_id, c.cluster_code, c.cluster_name, c.region, c.min_group_size;

COMMENT ON TABLE vw_cluster_qualified IS
  'Every APEX dashboard region joins through this view (is_qualified = ''Y'') so the 5-hospital rule lives in one place, not scattered across every chart query.';

-- Convenience view: only the clusters that clear the threshold, ordered for display
CREATE OR REPLACE VIEW vw_cluster_active AS
SELECT cluster_id, cluster_code, cluster_name, region, hospital_count
FROM   vw_cluster_qualified
WHERE  is_qualified = 'Y'
ORDER BY hospital_count DESC, cluster_name;

-- Convenience view: sub-threshold clusters, for the admin "watch list" page
CREATE OR REPLACE VIEW vw_cluster_watchlist AS
SELECT cluster_id, cluster_code, cluster_name, region, hospital_count,
       min_group_size, (min_group_size - hospital_count) AS hospitals_short
FROM   vw_cluster_qualified
WHERE  is_qualified = 'N'
ORDER BY hospitals_short ASC;
