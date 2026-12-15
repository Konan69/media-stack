# Quickstart: macOS (Apple Silicon & Intel)

macOS is a first-class environment for this entire stack — Apple Silicon uses native **Metal** for FFrames and Blender/Baku, and **MPS** (or CPU) for Earshot audio QA.

## 1. Core Dependencies

```bash
brew install ffmpeg node rustup llvm uv
rustup-init -y
```

## 2. Install Agent Skills

```bash
./scripts/install-skills.sh
```

## 3. Install the Media Tools You Need

### HyperFrames (HTML/CSS/GSAP motion)
```bash
export HYPERFRAMES_NO_TELEMETRY=1
npx hyperframes doctor --json
```

### FFrames (Rust + Skia Metal + FFmpeg)
```bash
cargo install --locked cargo-fframes
cargo-fframes new hello-film --format landscape --fps 30 --yes
cd hello-film
cargo run --release -- render 0s..3s --draft
```
> On Apple Silicon, FFrames uses Skia Metal natively — no wrapper script needed.

### TakeOne (Live Web App Walkthroughs)
```bash
npm i -D takeone
# Or register as an MCP server: npx -y takeone mcp
```

### Baku (Headless Blender 5.3)
Download the macOS release from [`anomalyco/baku`](https://github.com/anomalyco/baku), add `ba` to your `PATH`, and symlink its `skills/baku` folder into `~/.agents/skills/baku`.

### Earshot & Real-Sound (SFX + Audio QA)
```bash
uv venv ~/.venvs/earshot
source ~/.venvs/earshot/bin/activate
# Synthesis only (fast, no GPU/model required):
uv pip install "earshot @ git+https://github.com/Leonxlnx/earshot"
# Full listening QA + MCP server (uses Apple Silicon MPS or CPU):
uv pip install "earshot[listen,mcp] @ git+https://github.com/Leonxlnx/earshot"
```

### Contact-Sheet Visual QA
```bash
uv pip install pillow
python3 scripts/stitch-sheet.py /tmp/qa.jpg frames/*.png
```
