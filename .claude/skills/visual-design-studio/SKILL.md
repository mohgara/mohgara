---
name: visual-design-studio
description: Produce publication-quality graphics with perfect text — posters, social media posts and stories, banners, flyers, announcements, certificates, logos and wordmarks, infographics, slide/cover images, release notes visuals, event invitations, ID badges, signage — in English and Arabic, exported as crisp PNG/PDF in every size needed. Use whenever the user asks to make, generate or design an image, graphic, poster, logo, banner, flyer, thumbnail or visual "like Ideogram / Midjourney / Canva / DALL·E", or asks for an image that contains words, numbers, a brand or a layout. Also use to write expert prompts for an external image model when a photographic scene is truly needed.
---

# Visual design studio

Goal: deliver graphics that beat text-to-image generators such as Ideogram
on what matters for real business use — **every letter spelled right, Arabic
shaped and right-to-left, exact brand colors, real logos, pixel-sharp at any
size, editable, and reproducible** — while still looking like a professional
designer made them.

## How this beats an image generator (and where it doesn't)

| | Image model (Ideogram etc.) | This skill (HTML/SVG → PNG) |
|---|---|---|
| Text spelling | Usually right, sometimes garbled | Always exact, it is real text |
| Arabic / bilingual | Often broken or unshaped | Correct shaping, RTL, mixed EN/AR |
| Brand colors & logo | Approximate | Exact hex, real SVG logo |
| Resolution | Fixed, upscaled | Vector-sharp, any size, 2×/3× |
| Several formats | Re-generate, results drift | One design → post, story, banner |
| Edit one word | Re-roll the whole image | Change the text, re-render in seconds |
| Photoreal people / scenes | **Strong** | Not possible natively → see §6 |

Be honest with the user about the last row. For photographic content, use the
hybrid workflow in §6: generate or supply the photo, then lay the text and
brand over it here.

## 1. Brief (ask only what's missing, otherwise pick sensible defaults)

- **Purpose & audience**: announcement, recruitment, event, KPI highlight, etc.
- **Exact text**: headline (≤ 8 words ideal), sub-line, details, call to action.
  Proof-read it back to the user if it's long or bilingual.
- **Formats**: default set below. Pick what the channel needs.
- **Brand**: colors, logo file (SVG preferred), fonts. Oasis default: teal
  `#0f7a72`, deep `#073f3b`, accent `#f2b84b`, Inter + IBM Plex Sans Arabic.
- **Mood**: corporate / clinical-calm / celebratory / urgent.

| Format | Size (CSS px, rendered at 2×) |
|---|---|
| Square post (Instagram, LinkedIn, X) | 1080x1080 |
| Portrait post | 1080x1350 |
| Story / Reel / Status | 1080x1920 |
| Landscape / LinkedIn / X banner image | 1600x900 |
| LinkedIn page cover | 1128x191 |
| Email header | 1200x400 |
| A4 poster / flyer (print, use `--pdf`) | 794x1123 (scale 3+) |
| Presentation cover 16:9 | 1920x1080 |
| Logo / icon | 1024x1024 (export transparent PNG + SVG) |

## 2. Design. Professional rules, not a template look

**Hierarchy**: one focal point. Headline 3–5× the body size. At most three
type sizes and two weights per design. Someone should get the message in
under 3 seconds.

**Grid & spacing**: margins ≥ 6–8 % of the short side. Align everything to one
left (or right for RTL) edge. Use a unit (`--u` = 1 % of short side) for all
sizes so one file scales to every format.

**Type**:
- Headlines: heavy weight (700–800), tight leading 1.0–1.1, letter-spacing
  −0.02em, `text-wrap: balance`.
- Small caps "kicker" above the headline: 0.12–0.16em tracking.
- Arabic: IBM Plex Sans Arabic, Noto Kufi Arabic, Cairo or Tajawal; leading
  1.3–1.5; never letter-space Arabic; set `dir="rtl"` on the element.
- Load fonts from Google Fonts with `display=block`; the renderer waits for them.

**Color**:
- 60/30/10: dominant background, secondary surface, one accent for the call to action.
- Text contrast ≥ 4.5:1 (≥ 3:1 for headlines ≥ 40 px). Verify, don't guess.
- Gradients: 2 stops in the same hue family, plus subtle radial glows, plus the
  grain overlay from the template, so they don't band. Avoid rainbow gradients.

**Depth & polish**: soft shadows (large blur, low opacity), 1px translucent
borders, rounded corners consistent across elements, SVG icons (inline, single
stroke weight). No clip-art, no emoji as icons, no stock-photo clichés.

**Avoid the "AI-generated look"**: purple-blue gradient on everything,
centered everything, glowing orbs, generic 3D blobs, fake UI screenshots,
lorem-ipsum density. Follow the `design-taste` skill if available.

**Data in visuals**: real numbers, right-aligned tabular figures, units always.
For charts follow the `dataviz` skill.

**Logos & wordmarks**: design in SVG on a 48 or 64 unit grid; geometric
primitives; test at 16 px and 512 px; supply mono (single-color), reversed
(on dark) and full-color versions; keep clear-space = cap height.

## 3. Build

1. Copy `templates/poster.html` (responsive, bilingual, grain, safe margins)
   into the working folder and edit content and tokens, or write a new HTML/SVG
   page following the same contract:
   - `html, body` sized by CSS vars `--w` and `--h` (the renderer sets them).
   - Every text block that must not overflow carries `data-fit`.
   - Images embedded as local files or data URIs (renders are offline-safe).
2. Render every format in one run:

```bash
node .claude/skills/visual-design-studio/scripts/render.mjs design.html out/name \
     --size 1080x1080,1080x1920,1600x900 --scale 2      # add --pdf for print
```

It writes `out/name-<W>x<H>.png` and exits non-zero on text overflow,
text off the canvas, fonts that failed to load, or page errors.

## 4. Quality gate. Look before you deliver

After rendering, **open every PNG with the Read tool and inspect it.** Fix and
re-render until all pass:

- [ ] Renderer printed `OK` for every size (no overflow, fonts loaded)
- [ ] Every word spelled exactly as briefed, Arabic connected and right-to-left
- [ ] One clear focal point; message readable in 3 seconds at phone size
- [ ] Nothing cramped against edges; margins equal; elements aligned
- [ ] No awkward line breaks (single orphan word, split names or numbers)
- [ ] Contrast sufficient; call to action stands out
- [ ] Brand colors and logo exact; logo not stretched
- [ ] Each format recomposed sensibly (story is not just a padded square)

Aim to iterate 2–3 times. The first render is a draft.

## 5. Deliver

- Give the PNGs (and PDF/SVG if relevant) with `SendUserFile`, display `render`.
- Keep the source HTML next to the outputs so any word can be changed later.
- Offer 2–3 distinct directions (e.g. bold/typographic, calm/clinical,
  photo-led) when the brief is open. Different layouts, not color swaps.

## 6. When a photo or illustration is required (hybrid workflow)

Claude cannot paint photoreal pixels itself. Instead:

1. Prefer a user-supplied photo, or one from an approved/licensed library.
2. Otherwise write an expert prompt for the user's image model (Ideogram,
   Midjourney, DALL·E, Firefly, Imagen) using `references/image-prompting.md`.
   Ask the model for the **scene only, with no text** and negative space where
   the copy will go.
3. Put the returned image into the HTML (`background-image` + a gradient scrim
   for contrast) and set all text, logo and branding here. The words stay
   perfect and brand-exact.

## Safety & ethics

- Don't imitate another organization's brand, logo or identity, or a real
  person, unless the user owns or is authorized to use it.
- No fabricated certificates, IDs, receipts or official documents meant to
  pass as genuine.
- Patient images or data: never use real patient identifiers or faces without
  documented consent; prefer illustrations or anonymised stock.
