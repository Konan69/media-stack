# Quickstart: Linux

Linux runs the entire stack natively with **Vulkan** (FFrames, Baku) and **CUDA / ROCm / CPU** (Earshot).

## 1. Core Dependencies

### Ubuntu / Debian
```bash
sudo apt-get update
sudo apt-get install -y ffmpeg libclang-dev pkg-config vulkan-tools build-essential python3-pil
```

Install Node.js 22+, Rust (`rustup.rs`), and `uv` (`curl -LsSf https://astral.sh/uv/install.sh | sh`).

Verify Vulkan GPU detection:
```bash
vulkaninfo --summary | grep -E 'GPU0|deviceName|deviceType'
```

## 2. Install Agent Skills

```bash
./scripts/install-skills.sh
```

## 3. Install the Media Tools You Need

### HyperFrames
```bash
export HYPERFRAMES_NO_TELEMETRY=1
npx hyperframes doctor --json
```

### FFrames (Rust + Skia Vulkan + FFmpeg)
```bash
cargo install --locked cargo-fframes
cargo-fframes new hello-film --format landscape --fps 30 --yes
cd hello-film
cargo run --release -- render 0s..3s --draft
```

### TakeOne (Live Web App Walkthroughs)
```bash
npm i -D takeone
```

### Baku (Headless Blender 5.3)
Download the Linux release from [`anomalyco/baku`](https://github.com/anomalyco/baku), add `ba` to `PATH`, and symlink `skills/baku` into `~/.agents/skills/baku`.

### Earshot & Real-Sound
```bash
uv venv ~/.venvs/earshot
source ~/.venvs/earshot/bin/activate
uv pip install "earshot[listen,mcp] @ git+https://github.com/Leonxlnx/earshot"
```
If you have an NVIDIA GPU, install the CUDA-enabled PyTorch wheel inside the same venv before running `earshot critique`.

### Contact-Sheet Visual QA
```bash
python3 scripts/stitch-sheet.py /tmp/qa.jpg frames/*.png
```
