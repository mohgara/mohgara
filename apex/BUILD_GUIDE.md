# Oasis Cluster Deck — Oracle APEX build guide

This turns the dashboard prototype (`oasis-cluster-deck` artifact) into a real
Oracle APEX application on top of the schema in `/sql`. Build against the
**Redwood** theme (Universal Theme successor) so the KPI cards, charts and
Interactive Grids get accessible defaults for free — this guide only adds the
Oasis-specific styling and region wiring on top.

Every region's data source below is copy-paste ready from
`apex/region_queries.sql`, which mirrors `/sql/05_reporting_views.sql`.

## Application shell

- **App theme**: Redwood Light, with Redwood Dark enabled as the alternate
  theme style and a theme-style switch in the nav bar (Shared Components →
  User Interface Details → Theme Style — set "Show Theme Style Selector").
- **Brand color**: set the app's Global CSS custom properties to the Oasis
  teal used in the prototype so cards, buttons and charts pick it up
  automatically:
  ```css
  :root{ --ut-theme-color-1: #0f7a72; --ut-theme-color-2: #095b55; }
  .t-Body--dark{ --ut-theme-color-1: #35d6c4; }
  ```
  (Shared Components → User Interface → Templates → Page → Global Page CSS,
  or Theme Roller for a no-code pass on the same variables.)
- **App-level authorization**: an `IS_QUALIFIED = 'Y'` clause never needs to
  live in a region — every source view already filters to qualified
  clusters, so a page can never accidentally show a sub-threshold group.
- **Navigation**: Cluster Overview, Cluster Deep Dive (drill target, hidden
  from the nav bar, reached from a card/tab), Hospital Directory, Watch List,
  Data Freshness (admin).

## Page 1 — Cluster Overview (home page)

1. **Faceted filter strip** (region type *Faceted Search*, or a simpler
   *Page Items* row if facets feel heavy): Region (LOV on `bi_cluster.region`),
   Date range (Today / 7d / 30d / 90d, page item `P1_RANGE`).
2. **Network KPI row** — region type **Cards**, static data source: 6 cards
   bound to `vw_network_summary` (single row). Card template: value as the
   card title (custom CSS class `.oasis-kpi-value` at 27px, tabular-nums),
   label as pre-text, and a badge region showing week-over-week delta computed
   in the SQL (`LAG` over a 2-row union of this week vs last week — see
   `region_queries.sql` §1b) with an up/down icon, never color alone.
3. **Cluster grid** — region type **Cards**, data source
   `vw_cluster_kpi_latest`. Card body: hospital-count badge (top-right, static
   text `#HOSPITAL_COUNT# hospitals`), an inline **Region → Chart → Dial /
   Gauge** sub-region driven by `OCCUPANCY_RATE`, a JET **Sparkline** chart
   sub-region driven by `vw_cluster_trend_daily` filtered to the card's
   `CLUSTER_ID` (chart AJAX region, `#CLUSTER_ID#` as a page-item-like
   substitution via a Classic Report column link is not needed — use a
   *Chart* region with a bind variable `:CLUSTER_ID` sourced from the Cards
   region's row, i.e. a **child region inside the Cards region template**).
   Card link: navigate to Page 2 passing `P2_CLUSTER_ID => #CLUSTER_ID#`.
   Card CSS class carries the cluster's categorical color as a CSS variable
   (`style="--hue: #CLUSTER_HUE#"`, computed in SQL — see §2) so the card's
   left border and gauge match the prototype exactly.
4. **Watch list note** — a static **Alert** region (`type: info`, icon
   `fa-info-circle`) sourced from `vw_cluster_watchlist`, listing sub-threshold
   clusters and how many hospitals they're short, linking to Page 9 (Watch
   List). This is what makes the "5+ hospitals only" rule visible, not just
   enforced silently.

## Page 2 — Cluster Deep Dive

Reached with `P2_CLUSTER_ID` set (from a card, a tab, or the comparison chart
on Page 1). Add a hidden item `P2_CLUSTER_ID` and a **Before Header** process
defaulting it to the first qualified cluster (`SELECT MIN(cluster_id) FROM
vw_cluster_active`) so the page never opens empty.

1. **Cluster tab strip** — region type **List** (template: "Tabs Container"),
   list entries generated from `vw_cluster_active`, each entry's target the
   same page with a different `P2_CLUSTER_ID`, current entry highlighted via
   `APEX_PAGE.GET_URL` condition `CLUSTER_ID = :P2_CLUSTER_ID`.
2. **Trend chart** — region type **Chart** (JET line/area, *not* dual-axis —
   two separate series toggled by a segmented **Region Selector** page item
   `P2_METRIC` (`Occupancy % ` / `Admissions`), each its own single-axis
   series from `vw_cluster_trend_daily`). Enable the chart's built-in
   crosshair + data-tip (`Show Value` = On, `Hover Behavior` = Dim Series) —
   this is native JET behavior, matching the prototype's custom hover exactly.
3. **Cluster snapshot** — region type **Static Content** with a **List View**
   of `vw_cluster_kpi_latest` (single row for `:P2_CLUSTER_ID`), one
   label/value pair per KPI, plus the same status-chip badge markup used on
   Page 1's cards (factor the chip HTML into a reusable PL/SQL function,
   `pkg_oasis_ui.status_chip(p_status)`, called from every region's column
   template so the chip never drifts between pages).
4. **Hospital breakdown grid** — region type **Interactive Grid**, source
   `vw_cluster_hospital_breakdown` filtered to `:P2_CLUSTER_ID`. Turn on
   *Highlight* conditional formatting on `HOSPITAL_STATUS` (row highlight,
   not a full-row fill — a left border stripe in the status color, via a
   custom Icon column + CSS class per status). This is the one region where
   IG's built-in sort/filter/search replaces the prototype's hand-rolled
   table sort for free.
5. **Cross-cluster comparison** — region type **Chart** (JET bar, single
   series = `OCCUPANCY_RATE` from `vw_cluster_kpi_latest`, one bar per
   cluster, direct-labeled, bar color bound to each cluster's stored hue so
   it matches the card/tab colors). Wire a **Dynamic Action** on the chart's
   `apexafterrefresh` / mark click event: `Set Value` on `P2_CLUSTER_ID` to
   the clicked bar's `CLUSTER_ID`, then refresh the trend chart, snapshot and
   grid regions — this is what makes clicking a bar re-target the whole page,
   same as the prototype's linked selection.

## Page 3 — Hospital Directory

Interactive Report over `bi_hospital` joined to `bi_cluster`, with a facet on
`region` and `status`; row action opens Page 4 (Hospital Detail — same shape
as Page 2 but scoped to one `hospital_id`, using `bi_fact_hospital_daily`
directly instead of the cluster views).

## Page 9 — Watch List (sub-threshold clusters)

Interactive Report on `vw_cluster_watchlist` — "N hospitals short of the
5-hospital cluster threshold" as a computed column, so ops leadership can see
exactly which regional group is closest to qualifying for its own dashboard.

## Page 10 — Data Freshness (admin)

Interactive Report on `bi_etl_log` for the current run, faceted by `status`;
a **Process** button (`Refresh selected hospital now`) calls
`pkg_oasis_cluster_etl.refresh_hospital` synchronously via
`APEX_APPLICATION.STOP_APEX_ENGINE`-safe PL/SQL process, so a support engineer
can retry one failed DB LINK without waiting for the nightly job. Restrict
this page to the `OASIS_BI_ADMIN` authorization scheme.

## Cross-cutting

- **Refresh cadence**: every card/chart region on Pages 1–2 is set to
  *Static* (reads the nightly-refreshed fact table, not a live DB LINK), with
  a page-level **Auto Refresh** of 5 minutes so the deck feels live between
  nightly ETL runs without hammering 27+ database links per page view — this
  is the same separation of concerns as the prototype's "Synced across N
  hospital Oracle DBs" strip, which is deliberately a status line, not a
  live query.
- **Status chips everywhere**: never encode GOOD/WARNING/SERIOUS/CRITICAL as
  color alone — every chip template pairs an icon + text label, matching the
  accessibility rule the prototype follows (see `dataviz` status-palette
  guidance if extending this).
- **One data contract, many pages**: because Pages 1, 2, 3 and 9 all read
  through the `vw_cluster_*` views instead of querying `bi_fact_hospital_daily`
  or hospital DB LINKS directly, the 5-hospital cluster rule and the status
  thresholds only ever need to change in `/sql/05_reporting_views.sql`.
