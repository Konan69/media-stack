---
name: video-direction
description: Story-first video planning, HyperFrames catalog enumeration, multi-layer compositing, edit anatomy, and visual/audio QA for product demos, explainers, launch films, and social clips.
---

# Video Direction

Start with the story: what the audience should see, hear, and feel. Establish what changes across the film and carry a subject, sound, or movement across cuts. Cut any effect that obscures the message.

## Gather First

Before choosing renderers or writing code, settle:
- **Type:** demo, explainer, launch film, testimonial, social clip, tutorial
- **Platform & aspect ratio:** `16:9` (web/YouTube), `9:16` (iOS/Reels/Shorts/TikTok), `1:1` (feeds)
- **Length & pacing**
- **Existing assets:** real screens, logos, footage, voiceover, music
- **One-off vs template/batch**

## Motion Catalog Rule (HyperFrames)

Before shortlisting effects or storyboarding (even if you later implement the motion in **FFrames**):

1. Export the full unfiltered catalog:
   ```bash
   cd scripts/hyperframes-catalog
   npm run --silent catalog > "$WORK/catalog.tsv"
   ```
   (Or run `npx hyperframes catalog --json` directly.)
2. Read the full catalog and inspect the manifest/source of candidate components and blocks — check controls, dependencies, timing, and whether they animate the subject, camera, or overlay.
3. Choose a fresh concept from the brief rather than recycling an old preset.

> **Privacy / Telemetry:** Export `HYPERFRAMES_NO_TELEMETRY=1` in your shell before running HyperFrames CLI commands.

## Layer Composition Guide

Combine layers deliberately based on what each contributes:

- **Programmatic motion (`hyperframes` / `fframes-video`):** typography, data-driven cuts, templates, transitions, batch variants (pair with `cinetic-studio` for direction and pacing craft).
- **Live web app capture (`takeone`):** deterministic Screen Studio-style walkthroughs with smooth cursor, click ripples, and eased zooms.
- **Live iOS app capture:** `xcrun simctl io booted recordVideo` (Xcode Simulator) or QuickTime device capture, framed into `9:16` or `16:9` with device bezels in code.
- **Editable 3D (`baku`):** whenever geometry, camera angle, lighting, or occlusion must change. Render transparent PNG sequences and composite in FFrames or HyperFrames.
- **Layered stills (`image-direction`):** parallax camera moves over separated background, subject, and foreground PNGs.
- **Sound (`real-sound` + `earshot`):** real licensed music cut on bar lines, real foley/SFX locked to picture frames, loudness mastered, and audited with `earshot critique`.

## Common Production Recipes

- **Product demo:** Script the core value → record live flow with `takeone` (or iOS Simulator) → add programmatic titles/callouts in `fframes-video` or `hyperframes` → score & QA with `real-sound` / `earshot` → export per platform.
- **Explainer:** Problem → shift → resolution → CTA; captions always (most social video plays muted); landscape for web/YouTube, vertical `9:16` for mobile.
- **Batch / personalized films:** Build one data-driven `fframes` or `hyperframes` template + company-agnostic `takeone` demo flows + automated contact-sheet QA (`scripts/stitch-sheet.py`).
- **Study an edit style:** Break a reference into a per-beat table (timestamp, shot type, transition, audio cue, duration) and extract 3–5 signature moves. Adopt the editing grammar, never the footage, script, or music.

## QA Before Delivery

1. Render a `3–5s` `--draft` slice first to verify motion timing and framing.
2. Extract key frames and stitch a contact sheet with `python3 scripts/stitch-sheet.py /tmp/qa.jpg frames/*.png`. Check for clipped text, tiny type, stray pointers, alpha halos, and safe-zone overlaps.
3. Run `earshot critique` on the final muxed `.mp4` and check loudness/sync.
