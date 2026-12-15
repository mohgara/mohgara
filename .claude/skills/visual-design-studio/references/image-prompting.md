# Expert prompts for external image models

Use only for the **pictorial layer** (photo, illustration, texture). Text,
logos and layout are added afterwards in HTML for exact results.

## Prompt structure (write in this order)

1. **Subject**: who/what, doing what. Be concrete ("a nurse reviewing a tablet
   at a ward station", not "healthcare").
2. **Setting**: place, time of day, environment details.
3. **Composition**: shot type (close-up / medium / wide), angle (eye-level,
   low, top-down), subject placement ("subject on right third"), and
   **negative space** ("clean empty area on the left 40 % for text").
4. **Lighting**: soft window light, golden hour, studio softbox, rim light.
5. **Style / medium**: editorial photograph, 35 mm, shallow depth of field;
   or flat vector illustration, isometric 3D, line art, watercolor.
6. **Color palette**: name the brand hues ("teal and warm amber accents,
   neutral whites").
7. **Mood**: calm, confident, hopeful, urgent.
8. **Exclusions**: "no text, no letters, no logos, no watermark, no extra
   fingers, no distorted faces".
9. **Technical**: aspect ratio matching the target format (1:1, 4:5, 9:16,
   16:9), high detail.

## Template

```
<style/medium> of <subject + action>, in <setting>, <composition with
negative space for text on the <side>>, <lighting>, color palette of <brand
colors>, <mood> mood, <camera/lens or rendering details>.
No text, no letters, no logos, no watermark. Aspect ratio <ratio>.
```

## Examples

**Healthcare announcement background, 16:9**
```
Editorial photograph of a diverse clinical team in a bright modern hospital
corridor looking at a wall-mounted dashboard, medium-wide shot from eye level,
team on the right third, soft clean empty wall area on the left 45 % for text,
soft diffused daylight, color palette of deep teal, white and warm amber
accents, calm confident mood, 35 mm lens, shallow depth of field, natural skin
tones. No text, no letters, no logos, no watermark. Aspect ratio 16:9.
```

**Abstract tech texture for a release banner, 4:1**
```
Abstract flowing network of fine glowing lines and soft nodes connecting
across a dark teal background, subtle depth, minimal, plenty of empty space
in the center, soft bokeh, color palette of teal #0f7a72 and amber #f2b84b,
premium corporate mood. No text, no logos. Aspect ratio 4:1.
```

**Flat illustration for a training flyer, 4:5**
```
Flat vector illustration of a support engineer at a laptop helping a doctor
on a video call, simple geometric shapes, limited palette of teal, sand and
off-white, subtle grain texture, generous empty space at the top third for a
headline, friendly professional mood. No text. Aspect ratio 4:5.
```

## Model-specific tips

- **Ideogram**: turn "Magic Prompt" off for precise control. Choose the
  Design/Realistic style to match. It can render text, but still add final
  copy in HTML for exactness and Arabic.
- **Midjourney**: append `--ar 16:9 --style raw --no text,letters,logo`.
- **DALL·E / GPT image**: describe negative space explicitly. It follows
  layout instructions well.
- **Firefly**: good for commercially safe imagery. Use its content credentials.

## Compositing checklist (in HTML)

- Use `object-fit: cover` and `object-position` to keep the subject.
- Add a scrim gradient (e.g. `linear-gradient(90deg, rgba(7,63,59,.92) 0 40%, transparent 70%)`)
  under the text so contrast is ≥ 4.5:1.
- Keep the photo's palette consistent with the brand (optionally a subtle
  `mix-blend-mode: multiply` teal overlay).
