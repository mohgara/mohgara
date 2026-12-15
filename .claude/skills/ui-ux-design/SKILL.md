---
name: ui-ux-design
description: UI/UX design rules for Oasis information system screens — Oracle APEX (Redwood) pages, clinical and operational dashboards, forms, prototypes and design reviews. Use when designing, building, restyling or reviewing any Oasis screen, page, region, report, KPI card, chart, form or prototype; when writing a UX spec or acceptance criteria for a page; when triaging a support ticket about usability, layout, color, contrast, RTL/Arabic, mobile or accessibility; or when a screen "looks wrong", is cluttered, or is hard for clinical/ops staff to use.
---

# UI/UX design — Oasis information system

Oasis screens are used by clinicians, nurses, bed managers, call-centre agents
and executives, often under time pressure, on shared hospital PCs, tablets and
wall monitors. A design is good when the right person finds the right number,
patient or action **in seconds and cannot misread it**. Visual polish comes
after that.

Apply this skill in order: **understand → structure → style → verify**. For a
review, jump to `references/review-checklist.md` and score the screen.

---

## 1. Understand the user and the task first

Before drawing anything, write down (in the spec, ticket or PR):

| Question | Example |
|---|---|
| Who uses it, in what setting? | Bed manager, standing at a ward PC, interrupted often |
| The one decision the screen supports | "Which cluster needs beds moved today?" |
| The 3–5 facts needed for that decision | Occupancy, ER wait, discharges pending |
| Frequency | Every 15 min vs once a month |
| Device | 1920×1080 desktop / 10" tablet / 55" wall screen |
| Language & direction | English LTR, Arabic RTL, or both |
| Data freshness the user expects | Live / hourly / nightly ETL |

If you cannot answer "the one decision", the screen is not ready to design —
raise it with the PMO/product owner rather than guessing.

## 2. Structure: layout and information hierarchy

- **Top-left (top-right in RTL) is the most important spot.** Put the summary
  KPI row there; details and tables go below.
- **Overview → drill-down → detail.** Home pages summarise; a click on a
  card/bar/row opens the deep-dive page with the filter carried over (APEX:
  pass page items in the link, e.g. `P2_CLUSTER_ID`).
- **One primary action per page/dialog**, styled as the hot button. Destructive
  actions are never primary and always confirm.
- **12-column grid**, consistent gutters. In APEX use region *Column Span* and
  *Start New Row* rather than custom CSS widths.
- **Max ~6 KPI cards in a row**, ~7±2 items in any menu/tab set. More than
  that → group or move to a secondary page.
- **Always show data freshness**: "Data as of 15-Dec-2026 02:10 (nightly)".
  Stale data (> expected interval) gets a warning badge, not silence.
- **Empty, loading and error states are designed, not default.** Every region
  needs a meaningful *No Data Found* message ("No incidents in the last 7 days")
  and a failure message that tells the user what to do next.
- **Consistent filter strip** at the top of the page (Region, Date range, …);
  filters persist when navigating between drill-down pages.

## 3. Style: Oasis visual system

Build on the **Redwood** theme so components inherit accessible defaults; only
override with the tokens below (put them in *Global Page CSS* or Theme Roller).

```css
:root{
  --oasis-primary:      #0f7a72;  /* Oasis teal — brand, primary buttons, links */
  --oasis-primary-dark: #095b55;  /* hover / pressed */
  --oasis-ink:          #1b2428;  /* body text */
  --oasis-muted:        #5b6b70;  /* secondary text, axis labels (≥4.5:1 on white) */
  --oasis-surface:      #ffffff;
  --oasis-canvas:       #f4f6f6;  /* page background */
  --oasis-border:       #d7dedf;

  /* Status — ALWAYS paired with an icon + text label, never color alone */
  --oasis-ok:      #1e7d3a;  /* fa-check-circle  "Normal"   */
  --oasis-warn:    #9a6200;  /* fa-exclamation-triangle "Watch" */
  --oasis-crit:    #b3261e;  /* fa-times-circle  "Critical" */
  --oasis-info:    #1f5fa8;  /* fa-info-circle   "Info"     */

  --ut-theme-color-1: var(--oasis-primary);
  --ut-theme-color-2: var(--oasis-primary-dark);
}
.t-Body--dark{ --oasis-primary:#35d6c4; --ut-theme-color-1:#35d6c4; }
```

**Typography**
- One font family (Redwood default). Sizes: 12 caption · 14 body · 16 emphasis
  · 20 section title · 27 KPI value. Don't invent sizes in between.
- Numbers use `font-variant-numeric: tabular-nums` and are right-aligned in
  tables so digits line up.
- Units and periods are always visible: "82 %", "47 min", "last 7 days".
- Sentence case for labels and buttons ("Save changes", not "SAVE CHANGES").

**Color rules**
- Brand teal is for interaction and identity, **not** for status.
- Red/amber/green mean status only — never decoration.
- Categorical colors (one per cluster/hospital) are fixed per entity and reused
  on every chart, card and tab so users learn them.
- Charts: follow the `dataviz` skill for palettes, direct labels and axes.
- Avoid full-row fills in grids; use a left-border stripe + status chip.

**Spacing**: 4-px scale (4, 8, 12, 16, 24, 32). Cards get 16 px padding, 16 px
gap. Whitespace separates groups better than borders do.

## 4. Healthcare-specific rules (patient-safety UX)

- **Patient identity banner** on any patient-context page: full name, MRN, DOB
  /age, sex, allergies flag — sticky, high contrast, never truncated without a
  tooltip. Two similar names must look different (show MRN prominently).
- **Never rely on color for clinical meaning** (allergies, critical labs, DNR,
  isolation): icon + text + color.
- **Dates unambiguous**: `15-Dec-2026` or ISO, never `12/11/26`. 24-hour time.
  Show the time zone for multi-site data if sites differ.
- **Abnormal values** flagged with symbol + text (`H`, `L`, `Critical`) beside
  the value, plus the reference range on hover/expand.
- **Confirm high-risk actions** (discharge, cancel order, delete record) with a
  dialog that restates *what* and *for whom* ("Cancel order CBC for
  Ahmed A. — MRN 123456?").
- **No silent auto-save on clinical data**; show saved/unsaved state clearly.
- **Session timeouts** warn 2 minutes ahead and preserve entered data.
- **Privacy**: mask identifiers on wall displays / executive dashboards;
  aggregate dashboards show no patient-level data.

## 5. Forms and data entry

- Label above the field, required fields marked with `*` **and** text
  ("Required"). Help text under the field, not in the placeholder.
- Group related fields in regions with clear headings; ≤ 2 columns on desktop,
  1 on tablet/mobile.
- Validate inline on leave, with a message that says how to fix it
  ("Enter a date after the admission date"), placed next to the field and
  summarised at the top for screen readers.
- Use the right APEX item: Select List / Popup LOV for controlled values,
  Date Picker for dates, Switch for yes/no, Number Field with min/max.
- Defaults reduce typing (today's date, current hospital, logged-in user).
- Keyboard: logical tab order, Enter submits single-field searches, Esc closes
  dialogs.

## 6. Accessibility (WCAG 2.2 AA — mandatory)

- Contrast ≥ 4.5:1 text, ≥ 3:1 large text, icons, chart marks and focus rings.
- Every interactive element reachable and operable by keyboard, with a visible
  focus indicator.
- Click/touch targets ≥ 24×24 px (44×44 on tablet screens).
- Images/icons that carry meaning have text alternatives; decorative icons are
  `aria-hidden`.
- Charts have a data table or summary alternative (APEX: enable the chart's
  accessibility description or add a toggle to an Interactive Report).
- Respect `prefers-reduced-motion`; no auto-rotating carousels on ops screens.
- Zoom to 200 % without horizontal scrolling of body text.

## 7. Bilingual / RTL (Arabic) support

- Set the APEX application's language-derived direction; Redwood mirrors
  layout automatically — don't hard-code `left`/`right`, use logical CSS
  (`margin-inline-start`, `padding-inline-end`, `border-inline-start`).
- Mirror directional icons (arrows, chevrons, "next"); do **not** mirror
  numbers, charts' time axis direction conventions agreed with users, logos,
  or media controls.
- Allow ~30 % text expansion; never put text in images.
- Numerals: agree per deployment (Western 0-9 is the usual choice for clinical
  values); be consistent across the app.
- Test every page in both directions before sign-off.

## 8. Responsive & display targets

| Target | Rule |
|---|---|
| Desktop 1366–1920 | Primary design target; no horizontal scroll |
| Tablet 768–1024 | Cards stack to 2 columns, grids become cards or allow column hiding |
| Wall monitor | Larger type (KPI ≥ 48 px), no hover-only info, auto-refresh with visible "updated hh:mm" |
| Print / PDF export | Hide nav and filters, keep header with date, page numbers |

## 9. Verify before you hand off

1. Run through `references/review-checklist.md`; fix every **Must** item.
2. Screenshot the page in light, dark, LTR and RTL (Playwright is available in
   cloud sessions; use deviceScaleFactor 1 for your own checks).
3. Check contrast of any new color pair (aim ≥ 4.5:1).
4. Tab through the page with the keyboard only.
5. Test with realistic data volumes: 0 rows, 1 row, typical, and worst case
   (long hospital names, 500+ rows, missing values).

## 10. How this fits service delivery

- **PMO / requirements**: attach a UX spec using section 1's table plus a
  wireframe or prototype link to every screen change request; acceptance
  criteria must include the review-checklist *Must* items.
- **Technical support**: classify UX tickets as *usability defect* (blocks or
  misleads the user — treat like a functional bug, especially patient-safety
  items in section 4), *accessibility defect* (WCAG failure — contractual), or
  *enhancement* (preference/polish — goes to backlog). Reference the checklist
  item ID in the ticket.
- **System administration**: theme style, Global Page CSS and Theme Roller
  changes are configuration — version them in this repo and promote through
  DEV → UAT → PROD like code; never hot-edit CSS in production.

## Output format

- **New screen**: UX brief (section 1 table) → layout sketch (regions in order,
  with APEX region types) → token/style notes → open questions.
- **Review**: table of findings with checklist ID, severity
  (Must / Should / Could), screenshot or region reference, and the concrete fix.
- **Prototype**: an HTML page that uses the tokens above, realistic sample data
  matching `/sql/06_sample_data.sql`, and a note on how each part maps to an
  APEX region.
