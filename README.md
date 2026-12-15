# Media Stack

An agent-first, open-source media production library and pointer index — wiring together the best open-source motion renderers, headless 3D, screen capture, sound synthesis/auditing, and visual QA tools with concise agent skills and cross-platform quickstarts.

Built so **coding agents** (Claude Code, Codex, Antigravity, Cursor, OpenCode, etc.) can pick the right renderer, inspect every available motion component, audit frames with contact sheets, and verify audio before handing off a finished video — while giving **humans** clear, readable docs and real output examples.

![Showcase contact sheet generated with scripts/stitch-sheet.py](examples/showcase-sheet.jpg)

> **See the rendered videos and layer breakdowns in [`examples/`](examples/README.md):**
> [`air-mail.mp4`](examples/air-mail.mp4) · [`calving.mp4`](examples/calving.mp4) · [`alloy.mp4`](examples/alloy.mp4) · [`horizon-eclipse.mp4`](examples/horizon-eclipse.mp4)

---

## Why This Exists

Most AI-generated videos fail in predictable ways: agents write slow ad-hoc Python/Pillow frame loops, ask image models to hallucinate UI text, flood their own context window with 40 raw PNGs, or ship silent/clipping audio they never listened to.

Instead of rebuilding every renderer from scratch, this repo is a **thin, composable library**:
1. **Official upstream pointers** to the best specialized media tools and their official agent skills.
2. **Router skills** (`skills/`) that teach agents when to use which tool and enforce visual + audio QA gates.
3. **Small cross-platform glue scripts** (`scripts/`) for contact-sheet QA, full catalog enumeration, Windows/WSL2 GPU bridging, and Colab GPU allocation.
4. **Platform quickstarts** (`docs/quickstarts/`) for **macOS**, **Linux**, **Windows / WSL2**, and **iOS / Mobile**.
5. **Reference outputs** (`examples/`) showing real renders and source artifacts produced by this stack.

---

## The Stack (Official Tools & Skills)

Every heavy tool below lives in its own upstream open-source repo. Install only the layers you need.

| Layer | Tool | What it does | Official Repo & Skill |
| --- | --- | --- | --- |
| **HTML/GSAP Motion** | **HyperFrames** | HTML/CSS/GSAP motion video framework, CLI, component/block registry, timeline editor | [`heygen-com/hyperframes`](https://github.com/heygen-com/hyperframes) (`npx skills add heygen-com/hyperframes`) |
| **Compiled GPU Motion** | **FFrames** | Programmatic motion graphics & shaders in Rust + SVG + Skia GPU (Metal/Vulkan) + FFmpeg | [`dmtrKovalenko/fframes`](https://github.com/dmtrKovalenko/fframes) (`npx skills add dmtrKovalenko/fframes`) |
| **Film Direction & React/Remotion** | **Cinetic** | Director's grammar (story beats, world tokens, carried transitions, taste rubric) + Remotion kit | [`Leonxlnx/cinetic`](https://github.com/Leonxlnx/cinetic) (`npx skills add Leonxlnx/cinetic`) |
| **Live Web App Demos** | **TakeOne** | Screen Studio-style headless web app recorder (smooth cursor, click ripples, eased zooms) | [`atharvadeosthale/takeone`](https://github.com/atharvadeosthale/takeone) (`npx skills add atharvadeosthale/takeone`) |
| **Headless 3D (Blender 5.3)** | **Baku (`ba`)** | Agent-first Blender 5.3 daemon, CLI + MCP, `bpy` in JavaScript (Psychoscript), transparent RGBA passes | [`anomalyco/baku`](https://github.com/anomalyco/baku) (skill bundled in release) |
| **SFX & Audio QA** | **Earshot** | 922-design UI/foley/ambience SFX synthesizer + automated listening QA (`earshot critique`) | [`Leonxlnx/earshot`](https://github.com/Leonxlnx/earshot) (`npx skills add Leonxlnx/earshot`) |
| **Real Soundtracks** | **Real-Sound** | Deterministic mixing/mastering from real licensed recordings locked to picture cue frames | [`Leonxlnx/earshot`](https://github.com/Leonxlnx/earshot) (`real-sound` skill in `skills/`) |
| **Faux Product UI** | **Stageshow** | Polished mocked product UI illustrations & animated cursor walkthroughs in React/CSS | [`benjitaylor/skills`](https://github.com/benjitaylor/skills) (`npx skills add benjitaylor/skills --skill stageshow`) |
| **Logos & Wordmarks** | **Make Logo** | Proportioned marks, wordmarks, and logo books | [`design.how`](https://design.how) (`make-logo`) |
| **Cloud GPU Allocation** | **Colab CLI** | Remote GPU sessions for neural TTS voice casting or heavy ML media jobs | `google-colab-cli` + [`scripts/colab-gpu-allocator.sh`](scripts/colab-gpu-allocator.sh) |

---

## Quickstart by Platform

Not everyone runs Windows or an NVIDIA GPU. Pick the guide for your machine:

- **macOS (Apple Silicon / Intel):** [`docs/quickstarts/macos.md`](docs/quickstarts/macos.md) — Metal-accelerated FFrames & Baku, Homebrew FFmpeg, MPS/CPU Earshot, `npx skills`.
- **Linux:** [`docs/quickstarts/linux.md`](docs/quickstarts/linux.md) — Native Vulkan/CUDA FFrames, Baku, and Earshot.
- **Windows / WSL2:** [`docs/quickstarts/windows-wsl2.md`](docs/quickstarts/windows-wsl2.md) — Bridging WSL2 agents to native Windows Vulkan (`scripts/fframes-win`) and `ba.exe`.
- **iOS & Mobile Workflows:** [`docs/quickstarts/ios.md`](docs/quickstarts/ios.md) — Recording iOS Simulator & physical iPhone flows, 9:16 vertical framing & safe zones, and mobile review.

### 1-Command Agent Skills Install (macOS / Linux / WSL2)

```bash
git clone https://github.com/Konan69/media-stack.git
cd media-stack
./scripts/install-skills.sh
```

Or install just this repo's router skills directly:

```bash
npx skills add Konan69/media-stack
```

---

## What's in This Repo

```text
media-stack/
├── skills/
│   ├── media-stack/SKILL.md        # Main agent router + production & QA rules
│   ├── image-direction/SKILL.md    # Stills, layer separation, web optimization
│   └── video-direction/SKILL.md    # Storyboarding, catalog rule, layer compositing
├── scripts/
│   ├── install-skills.sh           # Installs this repo + all official upstream skills
│   ├── stitch-sheet.py             # Stitches PNG/JPG frames into 1 labeled JPEG for QA
│   ├── hyperframes-catalog/        # Exports full unfiltered HyperFrames catalog to TSV
│   ├── fframes-win                 # WSL2 → native Windows Vulkan/FFmpeg bridge for FFrames
│   └── colab-gpu-allocator.sh      # Race-free, retry-aware Colab GPU allocator
├── docs/
│   └── quickstarts/
│       ├── macos.md
│       ├── linux.md
│       ├── windows-wsl2.md
│       └── ios.md
├── examples/
│   ├── README.md                   # Layer-by-layer breakdown of every showcase render
│   ├── showcase-sheet.jpg          # Contact sheet built with scripts/stitch-sheet.py
│   ├── air-mail.mp4                # Hybrid: Baku 3D + layered still + motion type + SFX
│   ├── calving.mp4                 # Hybrid: Baku 3D cube lattice + glacier still + type
│   ├── alloy.mp4                   # Code-driven 3D metallic sculpture
│   ├── horizon-eclipse.mp4         # FFrames Rust/Skia shader + orbital reveal + audio cues
│   ├── baku-hybrid-scene.js        # Sanitized Baku Psychoscript for Air Mail & Calving
│   └── horizon-eclipse-cues.json   # Frame-locked audio cue sheet for Horizon Eclipse
└── LICENSE                         # MIT (for original glue/skills; upstream tools keep their own licenses)
```

---

## Core Agent Workflow

1. **Decide the story & layers first** (`skills/video-direction/SKILL.md` / `skills/image-direction/SKILL.md`).
2. **Enumerate the full motion catalog** before picking effects:
   ```bash
   cd scripts/hyperframes-catalog && npm run --silent catalog > catalog.tsv
   ```
3. **Render a short draft first** (`3–5s` or `--draft`) to verify timing, framing, and GPU selection.
4. **Inspect with a single contact sheet** instead of reading 20 raw PNGs:
   ```bash
   python3 scripts/stitch-sheet.py /tmp/qa.jpg frames/*.png
   ```
5. **Audit audio before delivery** with `earshot critique` and `real-sound` loudness/sync checks.

---

## Licensing & Attribution

The skills, docs, and helper scripts written in this repository are licensed under the **MIT License** ([`LICENSE`](LICENSE)).

All linked upstream tools (`HyperFrames`, `FFrames`, `Baku` [GPL-3.0-or-later], `TakeOne`, `Cinetic` [MIT], `Earshot`, `Stageshow`, `Make Logo`) remain the property of their respective authors under their own licenses. This repository links to them and does not re-license third-party code.
