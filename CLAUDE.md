# CLAUDE.md

Oracle APEX + PL/SQL build package for Oasis Cluster Intelligence. See
`README.md` for the file map and `docs/ARCHITECTURE.md` for the design.

## Hard rules

- **Never commit credentials.** `sql/02_dblinks_template.sql` stays a
  commented template with `<wallet>` placeholders. No real passwords, TNS
  hosts, or hospital connection details anywhere in the repo.
- **APEX never queries hospital databases.** APEX region SQL
  (`apex/region_queries.sql`, BUILD_GUIDE) reads only the `vw_*` views in the
  consolidated `OASIS_BI` schema — no `@dblink` references, no base tables.
  DB LINKs are used only inside `PKG_OASIS_CLUSTER_ETL`.
- **The 5+ hospital rule lives in one place:** `vw_cluster_qualified`
  (driven by `bi_cluster.min_group_size`). Never hard-code `5` or
  `hospital_count >= …` in a reporting view or region query — join through
  `vw_cluster_qualified` / `vw_cluster_active` instead.
- **Keep `DBMS_ASSERT.SIMPLE_SQL_NAME` on `db_link_name`** before it is
  concatenated into dynamic SQL in the ETL package.

## Contracts that are easy to break

- **ETL error semantics:** `refresh_hospital` logs then re-raises (APEX
  retry button depends on it); `refresh_all` swallows per-hospital errors so
  one dead link never stops the run. Don't change either side.
- **`V_OASIS_DAILY_KPI` column list** (header of `sql/04_etl_package.sql`) is
  published by every hospital site. Changing it is a cross-site rollout, not a
  local edit — flag it rather than silently altering the MERGE.
- **Sample data ↔ prototype:** `sql/06_sample_data.sql` mirrors the numbers
  and names in the published dashboard prototype artifact (link in README).
  If you change seed data, call out that the prototype must be updated too.
- **`§N` numbering in `apex/region_queries.sql`** is referenced from
  `BUILD_GUIDE.md` and `CLICK_BY_CLICK_SETUP.md`. Renumbering or inserting a
  section means updating every reference in both docs.
- **Accessibility:** status/trend is never shown by color alone — always icon
  + text label (see BUILD_GUIDE). Keep that in any new region.

## Working here

- No Oracle database or test harness exists in this repo or the cloud
  container — SQL cannot be executed. Review changes by reading, and say so
  rather than claiming a script was run.
- Scripts are not idempotent: `01_schema.sql` uses plain `CREATE TABLE` and
  `06_sample_data.sql` inserts rows, so re-running needs a fresh schema. Views
  and packages use `CREATE OR REPLACE` and are safe to re-run.
- Install order is `01 → 03 → 04 → 05 → 06`; `02` is a manual DBA template,
  not part of the install run.
- Target audience for `apex/CLICK_BY_CLICK_SETUP.md` assumes no prior APEX
  experience — keep it step-by-step when editing.
