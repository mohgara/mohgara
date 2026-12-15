# Oasis UI/UX review checklist

Score every item **Pass / Fail / N/A**. All **Must** items pass before UAT
sign-off. Quote the ID (e.g. `UX-S3`) in tickets and review comments.

## Structure & content
| ID | Sev | Check |
|---|---|---|
| UX-S1 | Must | The page's primary decision/task is obvious within 5 seconds |
| UX-S2 | Must | Most important information sits in the top start corner |
| UX-S3 | Must | Data freshness ("as of …") is shown on every data page |
| UX-S4 | Must | Empty, loading and error states have meaningful, actionable messages |
| UX-S5 | Should | One primary button per page/dialog |
| UX-S6 | Should | ≤ 6 KPI cards per row; ≤ 9 items per menu/tab set |
| UX-S7 | Should | Drill-down keeps the user's filters and offers a clear way back |
| UX-S8 | Could | Page title and breadcrumb match the navigation label |

## Visual
| ID | Sev | Check |
|---|---|---|
| UX-V1 | Must | Only Oasis tokens / Redwood variables used; no ad-hoc hex colors |
| UX-V2 | Must | Status color always paired with icon + text |
| UX-V3 | Must | Numbers right-aligned, tabular figures, units shown |
| UX-V4 | Should | Type sizes limited to the defined scale |
| UX-V5 | Should | Spacing on the 4-px scale; consistent card padding/gaps |
| UX-V6 | Should | Entity colors (cluster/hospital) consistent across all charts and cards |
| UX-V7 | Should | Works in both Redwood Light and Dark theme styles |

## Patient safety (any page with patient context)
| ID | Sev | Check |
|---|---|---|
| UX-P1 | Must | Patient banner visible: name, MRN, DOB/age, sex, allergy flag |
| UX-P2 | Must | Dates unambiguous (DD-Mon-YYYY or ISO), 24-hour time |
| UX-P3 | Must | Abnormal/critical values flagged with symbol + text, not color alone |
| UX-P4 | Must | High-risk actions confirm what and for whom |
| UX-P5 | Must | No patient-identifiable data on aggregate/wall dashboards |
| UX-P6 | Should | Session-timeout warning preserves unsaved input |

## Forms
| ID | Sev | Check |
|---|---|---|
| UX-F1 | Must | Every field has a visible label (not placeholder-only) |
| UX-F2 | Must | Required fields marked with symbol and text |
| UX-F3 | Must | Validation messages say how to fix, appear next to the field |
| UX-F4 | Should | Correct item types (LOV, date picker, switch, number with range) |
| UX-F5 | Should | Sensible defaults pre-filled |

## Accessibility (WCAG 2.2 AA)
| ID | Sev | Check |
|---|---|---|
| UX-A1 | Must | Text contrast ≥ 4.5:1; UI/graphics ≥ 3:1 |
| UX-A2 | Must | Fully keyboard operable with visible focus |
| UX-A3 | Must | Targets ≥ 24×24 px (44×44 on tablet layouts) |
| UX-A4 | Must | Meaningful icons/images have text alternatives |
| UX-A5 | Must | Charts have a table or text alternative |
| UX-A6 | Should | Usable at 200 % zoom without horizontal scroll of text |
| UX-A7 | Should | Honours reduced-motion preference |

## Bilingual / RTL
| ID | Sev | Check |
|---|---|---|
| UX-R1 | Must | Layout mirrors correctly in RTL; no hard-coded left/right CSS |
| UX-R2 | Must | No truncated or overlapping text in Arabic (≈30 % expansion) |
| UX-R3 | Should | Directional icons mirrored; logos/numbers not mirrored |
| UX-R4 | Should | Numeral style consistent across the application |

## Responsive & performance
| ID | Sev | Check |
|---|---|---|
| UX-D1 | Must | No horizontal scroll at 1366 px desktop |
| UX-D2 | Should | Tablet layout usable (stacked cards, hidable columns) |
| UX-D3 | Should | Page interactive in < 3 s with production-size data |
| UX-D4 | Could | Print/PDF view hides nav and keeps header with date |

## Severity guide for support tickets
- **Must fail on a patient-safety (UX-P*) item** → treat as P1/P2 defect.
- **Other Must fail** → defect, fix in next patch release.
- **Should fail** → defect or enhancement per contract; schedule in backlog.
- **Could fail** → enhancement.
