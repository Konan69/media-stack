# Showcase Examples

Real outputs produced with this media stack, along with the source artifacts and layer breakdowns so both humans and agents can see how tools combine.

![Showcase contact sheet](showcase-sheet.jpg)

*(Generated with `python3 scripts/stitch-sheet.py examples/showcase-sheet.jpg --cols 3 --width 1600 --quality 80 ...`)*

---

## 1. Air Mail (`air-mail.mp4`)

- **Video:** [`air-mail.mp4`](air-mail.mp4) (6.0s · 1280×720 · 24 fps · H.264 + AAC)
- **3D Scene Script:** [`baku-hybrid-scene.js`](baku-hybrid-scene.js) (`params.ice = false`)
- **Stack used:**
  - **Baku (Blender 5.3 EEVEE):** 16 folded paper gliders rendered as a transparent RGBA PNG sequence (`film_transparent = true`) with area rim/dawn/bounce lighting.
  - **Layered Still:** Twilight urban skyline background plate.
  - **Programmatic Motion & Type:** Animated calligraphy title (`Air Mail`) with vector flight trail composited over the 3D pass.
  - **Sound:** Atmospheric breeze and paper-glide SFX mixed and verified with Earshot.

---

## 2. Calving — Study in Ice (`calving.mp4`)

- **Video:** [`calving.mp4`](calving.mp4) (6.0s · 1280×720 · 24 fps · H.264 + AAC)
- **3D Scene Script:** [`baku-hybrid-scene.js`](baku-hybrid-scene.js) (`params.ice = true`)
- **Stack used:**
  - **Baku (Blender 5.3 EEVEE):** 3×3×3 beveled metallic/glacier cube lattice with an emissive amber core, keyframed expansion/collapse, rendered with transparent alpha.
  - **Layered Still:** Glacial valley and reflective water foreground.
  - **Programmatic Type:** Clean title reveal (`CALVING / STUDY IN ICE`) timed to the lattice settle.
  - **Sound:** Crystalline/ice foley and ambient bed audited with Earshot.

---

## 3. Alloy (`alloy.mp4`)

- **Video:** [`alloy.mp4`](alloy.mp4) (9.0s · 1280×720 · H.264 + AAC)
- **Stack used:**
  - **Code-Driven 3D Motion:** Parametric twisted chrome-and-gold metallic ribbon sculpture with smooth orbital camera choreography and studio reflection lighting.
  - **Sound:** Metallic resonance and motion bed locked to rotation velocity.

---

## 4. Horizon Eclipse (`horizon-eclipse.mp4`)

- **Video:** [`horizon-eclipse.mp4`](horizon-eclipse.mp4) (14.0s · 1280×720 · 30 fps · H.264 + AAC)
- **Cue Sheet:** [`horizon-eclipse-cues.json`](horizon-eclipse-cues.json)
- **Stack used:**
  - **FFrames (Rust + Skia GPU + FFmpeg):** Procedural black-hole accretion shader, macro-to-orbit reveal, jump transition, and coastal astronaut arrival rendered on GPU.
  - **Sound (`real-sound` + `earshot`):** 5 frame-locked hit cues (`f=24`, `72`, `144`, `240`, `312` at 30 fps / 75 BPM) mixed deterministically and audited with `earshot critique`.
