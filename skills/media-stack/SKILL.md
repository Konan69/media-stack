---
name: media-stack
description: Agent router for end-to-end media production — motion graphics, live web/iOS app demos, 3D scenes, stills, sound design, and visual/audio QA. Routes each task to the right official tool and skill.
---

# Media Stack (Agent Router)

Start with the story and the deliverable, not the tool. Pick the smallest combination of layers that delivers the shot cleanly, and open the matching official upstream skill before executing.

## Tool & Official Skill Routing

| Need | Tool | Official Repo / Skill |
| --- | --- | --- |
| HTML/CSS/GSAP motion films, templates, timelines | **HyperFrames** | `heygen-com/hyperframes` (`hyperframes`, `hyperframes-cli`, `hyperframes-registry`, `media-use`) |
| Compiled GPU programmatic motion (Rust + SVG + Skia + FFmpeg) | **FFrames** | `dmtrKovalenko/fframes` (`fframes-video`) |
| Film direction grammar & React/Remotion compositions | **Cinetic** | `Leonxlnx/cinetic` (`cinetic`) |
| Screen Studio-style live web app walkthroughs | **TakeOne** | `atharvadeosthale/takeone` (`takeone`) |
| Headless editable 3D scenes & transparent passes (Blender 5.3) | **Baku (`ba`)** | `anomalyco/baku` (`baku` skill in release) |
| Synthesized UI/foley/SFX + automated audio QA listening | **Earshot** | `Leonxlnx/earshot` (`earshot`) |
| Real licensed soundtracks, deterministic mixing & mastering | **Real-Sound** | `Leonxlnx/earshot` (`real-sound`) |
| Faux product UI illustrations & cursor walkthroughs | **Stageshow** | `benjitaylor/skills` (`stageshow`) |
| Logos, marks, and wordmarks | **Make Logo** | `design.how` (`make-logo`) |
| Stills, layered assets, art direction | **Image Direction** | `image-direction` (in this repo) |
| Storyboarding, edit anatomy, motion catalog workflow | **Video Direction** | `video-direction` (in this repo) |

## Non-Negotiable Production Rules

1. **Never write ad-hoc Python/Pillow frame loops** for motion video. Use **HyperFrames**, **FFrames**, or **Cinetic**.
2. **List the full HyperFrames catalog before picking effects.** Run `npm run --silent catalog > "$WORK/catalog.tsv"` in `scripts/hyperframes-catalog` (or `hyperframes catalog --json`) before shortlisting or storyboarding so you don't repeat the same 3 effects from memory.
3. **Never ask an image/video model to render UI or dense text.** Capture real screens (`takeone` for web, Simulator/QuickTime for iOS) or build faux UI in code (`stageshow`), and overlay typography programmatically.
4. **Time a short draft before full renders.** Always render a 3–5s range or `--draft` pass first to verify pacing, framing, and GPU selection.
5. **Inspect visual output with contact sheets, not raw PNG floods.** Stitch frames into one labeled JPEG (`~150–300 KB`) before reading them in vision:
   - With Pillow: `python3 scripts/stitch-sheet.py /tmp/qa.jpg frames/*.png`
   - With FFmpeg only: `ffmpeg -y -pattern_type glob -i 'frames/*.png' -vf 'scale=540:-1,tile=3x3' -q:v 4 /tmp/qa.jpg`
6. **Verify audio before claiming a film is done.** Run `earshot critique` (and loudness/sync checks from `real-sound`) on the final muxed `.mp4`.
7. **Keep source layers independent.** Keep dialogue, music, SFX, captions, 3D passes (transparent PNGs), and background layers separate until final mux.

## Platform Notes

- **macOS (Apple Silicon):** Native Metal acceleration for FFrames and Blender/Baku; Homebrew FFmpeg; Earshot runs on MPS/CPU. See `docs/quickstarts/macos.md`.
- **Linux:** Native Vulkan/CUDA for FFrames, Baku, and Earshot. See `docs/quickstarts/linux.md`.
- **Windows / WSL2:** WSL2 Vulkan defaults to software `llvmpipe`. Build and render FFrames on Windows NTFS (`/mnt/c/...`) via `scripts/fframes-win` to hit the native Windows GPU. See `docs/quickstarts/windows-wsl2.md`.
- **iOS / Mobile:** Record iOS flows via Xcode Simulator (`xcrun simctl io booted recordVideo`) or QuickTime, and frame vertical exports at `1080x1920` (9:16) with platform safe zones. See `docs/quickstarts/ios.md`.

## Cloud GPU (Voice / TTS / Heavy ML)

When a workflow needs a remote GPU (e.g., neural TTS voice casting or heavy model inference), allocate without creating duplicate runtimes using `scripts/colab-gpu-allocator.sh -s <name> --probe A100 L4 T4`, keep weights remote, download verified outputs, and stop the session when finished.
