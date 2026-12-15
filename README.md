# Oasis Cluster Intelligence

Oracle APEX build package for a network-operations dashboard on top of the
**Oasis** hospital information system: every hospital runs its own Oasis
Oracle database, and this reports on each regional **cluster that groups
five or more hospitals** — occupancy, ER wait, admissions, readmission,
satisfaction, incidents — pulled nightly across the whole multi-database
estate.

**Live dashboard prototype:** https://claude.ai/code/artifact/c88eb968-5410-462f-af59-56e8c75f4910
(interactive, illustrative data matching `/sql/06_sample_data.sql` — this is
the visual build reference for the Oracle APEX app below, not the app itself).

## Contents

| Path | What it is |
|---|---|
| `docs/ARCHITECTURE.md` | Why a consolidated BI schema instead of live DB LINK fan-out, end to end |
| `sql/01_schema.sql` | Cluster / hospital dimensions, daily fact table, ETL log |
| `sql/02_dblinks_template.sql` | One `DB LINK` per hospital Oracle DB (wallet-based) |
| `sql/03_cluster_classification.sql` | The "5+ hospitals = qualified cluster" rule, in one view |
| `sql/04_etl_package.sql` | `PKG_OASIS_CLUSTER_ETL` — nightly multi-DB pull with per-hospital fault isolation |
| `sql/05_reporting_views.sql` | The views every APEX region reads from |
| `sql/06_sample_data.sql` | Seed data (4 qualified clusters / 27 hospitals + 2 sub-threshold) to demo immediately |
| `apex/BUILD_GUIDE.md` | Page-by-page Oracle APEX build spec (Redwood theme, regions, charts, dynamic actions) — the "why" |
| `apex/CLICK_BY_CLICK_SETUP.md` | **Start here to actually build it** — an in-order App Builder checklist, no prior APEX experience assumed |
| `apex/region_queries.sql` | Copy-paste SQL source for every region, numbered §1–§10, referenced throughout the checklist |
| `.claude/skills/visual-design-studio/` | Claude Code skill: posters, social posts, banners, logos and infographics with exact EN/AR text, rendered to PNG/PDF in every size, with automatic quality checks |
| `.claude/skills/ui-ux-design/` | Claude Code skill: Oasis UI/UX design rules (Redwood tokens, patient-safety UX, accessibility, RTL) and a scored review checklist |

## Quick start

```sql
-- against a fresh OASIS_BI schema
@sql/01_schema.sql
@sql/03_cluster_classification.sql
@sql/04_etl_package.sql
@sql/05_reporting_views.sql
@sql/06_sample_data.sql          -- demo data; skip once real DB LINKs are live
```

Then build the APEX application per `apex/BUILD_GUIDE.md`, pointing each
region at the matching query in `apex/region_queries.sql`. Wire real hospital
DB LINKs from `sql/02_dblinks_template.sql` and register them on
`bi_hospital` when each site is ready to go live; `PKG_OASIS_CLUSTER_ETL`
picks them up on the next nightly run.

## The cluster rule

A cluster only becomes a first-class group in every dashboard once it has
**5 or more ACTIVE hospitals** (`bi_cluster.min_group_size`, default 5).
Smaller groups stay visible in a Watch List page instead of disappearing or
fragmenting the network view — see `vw_cluster_watchlist`.
