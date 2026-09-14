# Architecture — Oasis Cluster Intelligence

## Problem

Every hospital runs its own Oasis information system on its own Oracle
database. Leadership needs one Oracle APEX application that reports on every
**cluster** (regional network group) that has **5 or more hospitals**,
without querying 20+ live databases on every page view.

## Shape

```
 Hospital #1 Oracle DB (Oasis)  ─┐
 Hospital #2 Oracle DB (Oasis)  ─┤   DB LINK mesh        Nightly ETL              Oracle APEX
 Hospital #3 Oracle DB (Oasis)  ─┼──  (one link per   ──  PKG_OASIS_CLUSTER_ETL ──  reads only
        ...                     ─┤    hospital DB,        MERGEs into              vw_cluster_*
 Hospital #N Oracle DB (Oasis)  ─┘    read-only user)     bi_fact_hospital_daily   views
```

1. **Source layer** — unchanged, per-hospital Oasis Oracle databases. Each
   site publishes one narrow view, `V_OASIS_DAILY_KPI`, so the pull is a
   single summarized row per day, not a distributed join over transactional
   tables (see the contract documented at the top of
   `/sql/04_etl_package.sql`).
2. **Link layer** — one Oracle `DB LINK` per hospital, named and registered
   in `bi_hospital.db_link_name` (`/sql/02_dblinks_template.sql`). A
   read-only account, ideally wallet-authenticated, scoped to that one view.
3. **Consolidation layer** — `PKG_OASIS_CLUSTER_ETL.refresh_all`
   (`/sql/04_etl_package.sql`) runs nightly via `DBMS_SCHEDULER`, pulling
   every ACTIVE hospital in turn with per-hospital fault isolation (one dead
   link never blocks the rest) and logging every attempt to `bi_etl_log`.
   Results land in `bi_fact_hospital_daily`, grain = hospital × day.
4. **Cluster qualification** — `vw_cluster_qualified`
   (`/sql/03_cluster_classification.sql`) is the single place the "5 or more
   hospitals" rule is evaluated. Every reporting view and every APEX page
   joins through it, so the rule can't drift between pages.
5. **Reporting layer** — `/sql/05_reporting_views.sql`: cluster KPI summary,
   90-day trend, hospital breakdown, network totals. This is the only layer
   Oracle APEX talks to.
6. **Presentation layer** — the Oracle APEX application described in
   `/apex/BUILD_GUIDE.md`, region-by-region, with `/apex/region_queries.sql`
   as the exact SQL for each region.
7. **Prototype** — the published dashboard artifact is a static, illustrative
   build reference: same KPI set, same cluster/hospital names and numbers as
   `/sql/06_sample_data.sql`, so what leadership previews matches what the
   demo Oracle instance actually renders once the APEX app is built.

## Why consolidate instead of querying DB LINKs live

- **Latency & blast radius** — a Page 1 render that fans out to 27+ live
  database links is one slow or down hospital network away from a blank
  dashboard. A nightly MERGE with per-hospital fault isolation means a dead
  link degrades to "yesterday's number for that one hospital," not an error
  page.
- **One security boundary** — APEX only ever authenticates against the
  consolidated `OASIS_BI` schema; DB LINK credentials live in a wallet on the
  ETL host, never in session state or APEX component definitions.
- **Auditable freshness** — `bi_etl_log` gives the admin page
  (`BUILD_GUIDE.md` Page 10) a per-hospital freshness/failure trail that a
  live distributed query can't provide.

## Extending the cluster threshold

`bi_cluster.min_group_size` defaults to 5 but is set per cluster, not
hard-coded — a network that wants a different threshold for one region
changes one row, not a view definition.
