---
name: image-direction
description: Art direction, still generation, layer separation, product mockups, and web optimization for decks, landing pages, social posts, and motion keyframes.
---

# Image Direction

Use this skill whenever a page, deck, social post, or motion shot needs a still image or layered visual assets.

## Pick the Right Approach

- **Real screenshot + code overlay** for any actual product UI. Image models hallucinate interfaces; never generate UI.
- **Faux product UI in code (`stageshow`)** when you need clean marketing product shots or animated cursor illustrations.
- **Logos (`make-logo`)** — design or craft marks intentionally rather than prompting generic raster logos.
- **AI generation / editing** for original scenes, textures, hero metaphors, lighting/lens variants, and separated parallax layers.
- **Real photography (Openverse / Wikimedia / licensed stock)** for editorial pieces and explainers where authenticity matters.

## Prompting Structure

Specify: **subject + setting + style + lighting + composition + technical specs (aspect ratio, resolution)**.

- Lock what must stay fixed when iterating on a series; change one variable at a time (lens, light, or framing).
- Never ask an image model for small or dense copy — overlay final typography in code.
- Always check downloaded originals for actual file type, pixel dimensions, crop, anatomy, lettering, and AI artifacts. Drop anything that reads as obviously generated.

## Layered Assets for Motion

When preparing stills for camera moves in **FFrames** or **HyperFrames**:

1. Approve the hero still first.
2. Request or separate:
   - Clean background with occluded regions reconstructed
   - Transparent subject PNG (same canvas size)
   - Transparent foreground / shadow / highlight passes (same canvas size)
3. Inspect every alpha channel over both light and dark backgrounds before compositing.
4. Reassemble at zero offset and test both ends of the camera move for edge gaps.

## Standard Sizes & Web Optimization

| Surface | Target Dimensions |
| --- | --- |
| Hero / OG / Social link card | `1200×630` (full-width hero: `1920×1080`) |
| LinkedIn feed / X feed | `1200×627` / `1200×675` |
| Instagram square / portrait | `1080×1080` / `1080×1350` |
| Stories / Reels / Shorts / iOS 9:16 | `1080×1920` |
| Product mockups | `2×` real screenshots framed cleanly |

- Default to **WebP** (or **AVIF** with JPEG fallback) at quality `75–85%`, targeting `< 200 KB` for hero/OG stills.
- Use **PNG** only for transparency or crisp UI screenshots; **SVG** for logos and icons.
- Always set explicit `width` and `height` to prevent layout shift and inspect rendered assets at delivery size.
