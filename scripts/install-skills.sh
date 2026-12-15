#!/usr/bin/env bash
# Install the official upstream agent skills + this repo's media-stack router skills.
# Works on macOS, Linux, and Windows/WSL2 (requires Node.js / npx).
set -euo pipefail

if ! command -v npx >/dev/null 2>&1; then
  echo "Error: npx not found. Install Node.js 20+ first." >&2
  exit 1
fi

echo "==> Installing media-stack router skills (Konan69/media-stack)..."
npx --yes skills add Konan69/media-stack -y || true

echo "==> Installing HyperFrames official skills (heygen-com/hyperframes)..."
npx --yes skills add heygen-com/hyperframes -y || true

echo "==> Installing FFrames official skill (dmtrKovalenko/fframes)..."
npx --yes skills add dmtrKovalenko/fframes -y || true

echo "==> Installing TakeOne official skill (atharvadeosthale/takeone)..."
npx --yes skills add atharvadeosthale/takeone -y || true

echo "==> Installing Cinetic official skill (Leonxlnx/cinetic)..."
npx --yes skills add Leonxlnx/cinetic -y || true

echo "==> Installing Earshot & Real-Sound official skills (Leonxlnx/earshot)..."
npx --yes skills add Leonxlnx/earshot -y || true

echo "==> Installing Stageshow skill (benjitaylor/skills)..."
npx --yes skills add benjitaylor/skills --skill stageshow -y || true

cat <<'EOF'

Done! Additional skills distributed with their own releases:
  - Baku (headless Blender 5.3): https://github.com/anomalyco/baku (symlink skills/baku from the release)
  - Make Logo: https://design.how (well-known skill: make-logo)
EOF
