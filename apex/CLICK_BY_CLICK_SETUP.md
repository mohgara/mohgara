# Oasis Cluster Deck — click-by-click build checklist

A literal, in-order checklist for building the app yourself in Oracle APEX
App Builder. It assumes no prior APEX experience. Menu wording is stable
across recent versions (APEX 22–24.x); if a label differs slightly in your
version, it will be the nearest match under the same top-level menu named
below.

Companion files, already in this repo:
- `/sql/01_schema.sql` … `/sql/06_sample_data.sql` — run once, in Part 2
- `/apex/region_queries.sql` — every region's SQL, numbered §1–§10, referenced by number below
- `/apex/BUILD_GUIDE.md` — the narrative version of this same build, if you want the "why" behind a step

---

## Part 0 — Before you start

- [ ] Access to an Oracle APEX workspace with Application Express **Developer** (or **Administrator**) role
- [ ] SQL Workshop access on that workspace (to run the `/sql` scripts)
- [ ] This repo checked out or open in a second tab, so you can copy SQL straight from `/sql` and `/apex/region_queries.sql`

If you don't have a workspace yet, pick one:

**A — apex.oracle.com (fastest, free, good for a pilot).**
Go to `apex.oracle.com`, choose "Request a Workspace," fill in a workspace name, a schema name (e.g. `OASIS_BI`), your email, and an admin username/password. Oracle emails you a workspace sign-in link — use that going forward.

**B — Oracle Cloud Autonomous Database, Always Free tier (recommended for anything beyond a pilot).**
In OCI Console → Autonomous Database → Create Autonomous Database, pick the Always Free shape. Once it's provisioned, open the database's **Database Actions** page → **APEX** to reach App Builder for that database's built‑in workspace. Note the connection string now — you'll need it later when wiring real hospital `DB LINK`s.

**C — An existing corporate/on-prem APEX instance.**
Ask your DBA/APEX admin for a workspace against a schema named `OASIS_BI` (or your naming convention), with your account granted the **Application Express Developer** role.

---

## Part 1 — Provision the schema

1. Sign in to your workspace → **SQL Workshop** → **SQL Scripts**.
2. Click **Upload** (or **Create**) and run each file from `/sql`, **in this exact order**, waiting for "0 errors" each time before moving to the next:

   | # | File | What it does |
   |---|---|---|
   | 1 | `01_schema.sql` | Creates `bi_cluster`, `bi_hospital`, `bi_fact_hospital_daily`, `bi_etl_log` |
   | 2 | `03_cluster_classification.sql` | Creates `vw_cluster_qualified` / `vw_cluster_active` / `vw_cluster_watchlist` — the 5-hospital rule |
   | 3 | `04_etl_package.sql` | Creates `PKG_OASIS_CLUSTER_ETL` and schedules the nightly job |
   | 4 | `05_reporting_views.sql` | Creates every view the app's regions read from |
   | 5 | `06_sample_data.sql` | Seeds 4 qualified clusters (27 hospitals) + 2 sub-threshold clusters, with 14 days of demo KPI data — **skip this one in production** once real hospital `DB LINK`s are wired (see `/sql/02_dblinks_template.sql`) |

3. Verify before moving on — **SQL Workshop → SQL Commands**, run:
   ```sql
   SELECT * FROM vw_cluster_active;
   ```
   You should get 4 rows: Coastal Metro (9), Central Highlands (7), Eastern Valley (6), Northern Frontier (5).

---

## Part 2 — Create the application shell

1. **App Builder → Create → New Application.**
2. Name: `Oasis Cluster Deck`.
3. Leave the default **Home** page — you'll repurpose it as Page 1 in Part 3.
4. Appearance → Theme: **Redwood Light** (default in current APEX). Leave as-is; Redwood Dark is added as an alternate style in step 6.
5. Click **Create Application**.
6. Turn on the dark-mode switcher: **Shared Components → User Interface → Templates** (or **User Interface Attributes**, depending on version) → find the **Theme Style** setting → enable **Show Theme Style Selector**. This gives every page a light/dark toggle for free, matching the prototype.
7. Brand the accent color: **Shared Components → User Interface → Templates → Page → [your page template] → Global Page CSS** (or use **Theme Roller** → Custom CSS) and paste:
   ```css
   :root{ --ut-theme-color-1: #0f7a72; --ut-theme-color-2: #095b55; }
   .t-Body--dark{ --ut-theme-color-1: #35d6c4; }
   ```

---

## Part 3 — Page 1: Cluster Overview

Rename the existing Home page: **Page Designer** on Page 1 → Page property **Name** → `Cluster Overview`.

### 3.1 Filter strip
- [ ] Add a **Region** → Type: **Static Content**, Title: "Filters", position: above everything else.
- [ ] Inside it, add page items: `P1_RANGE` (Select List, values `7`/`14`/`30`/`90`, default `7`) and `P1_REGION` (Select List, LOV = `SELECT DISTINCT region d, region r FROM bi_cluster`, default null = "All regions").

### 3.2 Network KPI row
- [ ] Add **Region** → Type: **Cards**, Title: "Network Overview".
- [ ] Source → **SQL Query** → paste **region_queries.sql §1** (`SELECT * FROM vw_network_summary`).
- [ ] Cards attributes: Title = a KPI label column, Body = the value column (one card per metric means you actually want 6 small static Value/Badge sub-regions instead of one Cards region over one row — simplest build: add 6 separate **Region → Type: Value / Badge List** items side by side in a sub-region, each bound with its own tiny SQL `SELECT occupancy_rate FROM vw_network_summary` etc., OR use one **Cards** region with the query pivoted to one-row-per-metric via a `UNION ALL` — either works; the single-row form above is simplest to wire first and refine later).

### 3.3 Cluster grid (the centerpiece)
- [ ] Add **Region** → Type: **Cards**, Title: "Hospital Clusters", Static ID: `cluster_cards`.
- [ ] Source → SQL Query → **region_queries.sql §2**.
- [ ] Cards → Card attributes:
  - Title: `#CLUSTER_NAME#`
  - Subtitle/Badge (top-right): static text `#HOSPITAL_COUNT# hospitals`
  - Card Link: **Page 2**, pass item `P2_CLUSTER_ID` = `#CLUSTER_ID#`
  - Custom Attributes: `style="--hue:#CLUSTER_HUE#"` and CSS classes `oasis-cluster-card` (so your custom CSS can pick up the border/gauge color per row)
- [ ] Under **Appearance → CSS Classes** for the region, note the class name so you can target it from Global Page CSS (Part 2, step 7) with something like:
  ```css
  .oasis-cluster-card{ border-left:4px solid var(--hue); border-radius:16px; }
  ```
- [ ] (Optional polish, do this after the basic build works) Add a **Chart** sub-region inside the card template for the 14-day sparkline, source = **region_queries.sql §2b**, bound to `:CLUSTER_ID` from the card row — this is the one piece of Page Designer that benefits from following along with `BUILD_GUIDE.md`'s "Page 1 → 3" section, since card sub-regions are configured through the card template editor, not a normal child region.

### 3.4 Watch-list note
- [ ] Add **Region** → Type: **Alert**, Template Options → Type: **Info**, Title: "Below cluster threshold".
- [ ] Source → SQL Query → **region_queries.sql §9** (`SELECT * FROM vw_cluster_watchlist`), then in the region's static text / PL/SQL Dynamic Content, loop and print e.g. *"Riverside Cluster — 2 hospitals short of the 5-hospital threshold."*
- [ ] Link the region to Page 9 (build that page in Part 6).

**Test now:** Run Page 1. You should see the 6 KPI values, 4 cluster cards (Coastal Metro largest), and the watch-list note mentioning Riverside and Island Health.

---

## Part 4 — Page 2: Cluster Deep Dive

1. **Create Page → Blank Page**, Name: `Cluster Deep Dive`, do **not** add it to the navigation menu (it's a drill-down target, reached from Page 1 cards).
2. Add a hidden **Page Item** `P2_CLUSTER_ID` (Type: Hidden, Value Protected: No so it can be set from a link).
3. **Page → Processing → Before Header** → PL/SQL process:
   ```sql
   IF :P2_CLUSTER_ID IS NULL THEN
     SELECT MIN(cluster_id) INTO :P2_CLUSTER_ID FROM vw_cluster_active;
   END IF;
   ```
   (so the page never opens empty if reached without a card click).
4. Add **Page Item** `P2_METRIC` (Type: Radio Group / Segmented, values `OCC`=Occupancy %, `ADM`=Admissions, default `OCC`) — drives which trend query runs.

### 4.1 Cluster tab strip
- [ ] Add **Region** → Type: **List**, Template: **Tabs Container** (or **Tabs** list template).
- [ ] List source: **region_queries.sql §3**.
- [ ] Each list entry's target: Page 2, set `P2_CLUSTER_ID` to that row's `CLUSTER_ID`.
- [ ] Current-entry condition: `CLUSTER_ID = :P2_CLUSTER_ID`.

### 4.2 Trend chart
- [ ] Add **Region** → Type: **Chart** → JET Chart, Type: **Line** (Area sub-type on), Title: "Cluster Trend".
- [ ] Series source → SQL Query, switch between **region_queries.sql §4** (occupancy) and **§4b** (admissions) via a **Dynamic Action** on `P2_METRIC` change → Action: **Refresh** this chart region (put the `CASE :P2_METRIC` branch directly in one combined query instead of swapping queries, simplest: use one query with `DECODE(:P2_METRIC,'ADM',admissions,occupancy_rate) AS series_value`).
- [ ] Chart attributes: **Show Value** = On, **Hover Behavior** = Dim Series — this gives you the crosshair/tooltip behavior natively, no custom JS needed.

### 4.3 Cluster snapshot
- [ ] Add **Region** → Type: **Static Content** (or **List View**), Source: **region_queries.sql §5**.
- [ ] Render as label/value pairs (one row per KPI) plus a status badge — reuse APEX's built-in **Badge List** report template on a one-row report for the cleanest result.

### 4.4 Hospital breakdown grid
- [ ] Add **Region** → Type: **Interactive Grid**, Title: "Hospitals in this Cluster".
- [ ] Source → SQL Query → **region_queries.sql §6**.
- [ ] Column `HOSPITAL_STATUS` → **Format** → add **Icon** column type or **Highlight** conditional formatting so CRITICAL/SERIOUS/WARNING/GOOD get distinct chips (never color alone — pair the color with the status text, which the query already returns).
- [ ] This region's own sort/filter/search is enabled by default — nothing else to configure.

### 4.5 Cross-cluster comparison
- [ ] Add **Region** → Type: **Chart** → JET Bar Chart, Title: "Cross-Cluster Comparison".
- [ ] Source → **region_queries.sql §7**, bar color bound to `CLUSTER_HUE`.
- [ ] Add a **Dynamic Action**: Event = **Chart data point selected / Click**, Action = **Set Value** on `P2_CLUSTER_ID` from the clicked bar's `CLUSTER_ID`, then a second action **Refresh** on the trend chart, snapshot region, and IG — this links clicking a bar to re-targeting the whole page, same as the prototype.

**Test now:** From Page 1, click each cluster card in turn — the tab strip, trend chart, snapshot, grid, and comparison chart should all update to match.

---

## Part 5 — Page 3: Hospital Directory

1. **Create Page → Interactive Report**, Name: `Hospital Directory`, add to navigation.
2. Source → **region_queries.sql §8**.
3. Add facets on `REGION` and `STATUS` (Interactive Report → Search Bar → enable Facets, or add a separate Faceted Search region pointed at the same table).
4. Row action (Link column on `HOSPITAL_NAME`) → navigates to a new **Page 4 (Hospital Detail)**, same shape as Page 2 but scoped to one `hospital_id` against `bi_fact_hospital_daily` directly — build this only once Page 2 is working, by cloning it and swapping the source table.

---

## Part 6 — Page 9: Watch List

1. **Create Page → Interactive Report**, Name: `Watch List`, add to navigation.
2. Source → **region_queries.sql §9**.
3. This is what Page 1's Alert region (§3.4) links to.

---

## Part 7 — Page 10: Data Freshness (admin)

1. **Create Page → Interactive Report**, Name: `Data Freshness`.
2. Source → **region_queries.sql §10**.
3. **Shared Components → Authorization Schemes** → create `OASIS_BI_ADMIN` (e.g. `:APP_USER` in a DB role or a static list), then set this page's **Authorization Scheme** to it so only admins see it.
4. Add a **Button** → "Retry selected hospital" → Dynamic Action / Process running:
   ```sql
   pkg_oasis_cluster_etl.refresh_hospital(:P10_HOSPITAL_ID, TRUNC(SYSDATE)-1);
   ```

---

## Part 8 — Final pass

- [ ] **Page-level Auto Refresh** on Pages 1–2: Page property **Auto Refresh** = 300 (5 min) — the deck should feel live between nightly ETL runs without re-hitting hospital `DB LINK`s (all regions read the consolidated schema only, per `docs/ARCHITECTURE.md`).
- [ ] Click through both theme styles (light/dark) and confirm the teal accent and status colors hold up in both.
- [ ] Resize the browser to ~400px wide and confirm cards and the IG scroll/stack instead of overflowing.
- [ ] Once satisfied, move from `06_sample_data.sql` to real hospital `DB LINK`s per `/sql/02_dblinks_template.sql`, register each hospital's `db_link_name` in `bi_hospital`, and let `PKG_OASIS_CLUSTER_ETL_NIGHTLY` take over.
