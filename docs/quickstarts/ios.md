# Quickstart: iOS & Mobile Workflows

This guide covers two iOS workflows:
1. **Capturing & producing videos for iOS apps and vertical mobile platforms (9:16).**
2. **Reviewing & steering agent media renders from an iPhone/iPad.**

---

## 1. Capturing Live iOS App Flows (on macOS)

Never ask an AI model to generate fake iOS app screens. Capture real footage and composite it in **HyperFrames**, **FFrames**, or **Cinetic**.

### Option A: Xcode Simulator (scriptable & repeatable)
```bash
# Start recording the booted simulator directly to H.264 MP4
xcrun simctl io booted recordVideo --codec=h264 --force /tmp/ios-flow.mp4
# Press Ctrl+C when the flow finishes
```

### Option B: Physical iPhone over USB
1. Connect iPhone via USB and open **QuickTime Player → File → New Movie Recording**.
2. Click the arrow next to Record and select your iPhone as camera (and audio if needed).
3. Save the `.mov` and normalize to constant-frame-rate H.264 before compositing:
   ```bash
   ffmpeg -y -i ios-raw.mov -vf "fps=60" -c:v libx264 -crf 18 -pix_fmt yuv420p -movflags +faststart ios-clean.mp4
   ```

---

## 2. Framing & Safe Zones for iOS / Vertical Video

| Target | Dimensions | FPS | Notes |
| --- | --- | --- | --- |
| Reels / TikTok / Shorts / Stories | `1080×1920` (9:16) | 30 or 60 | Keep captions & focal UI inside central safe zone: `top ≥ 220px`, `bottom ≥ 380px`, `sides ≥ 60px` |
| App Store Preview (6.9" / 6.7" iPhone) | `886×1920` or `1080×1920` | 30 | H.264 / ProRes, 15–30s max, stereo AAC |
| Mobile-friendly square / feed | `1080×1350` (4:5) or `1080×1080` | 30 | High legibility on LinkedIn & Instagram feeds |

### Re-encode for Instant iOS Playback (`yuv420p` + `faststart`)
iOS Safari, Messages, and Photos reject 10-bit `yuv444p` exports. Always finalize with:
```bash
ffmpeg -y -i master.mp4 \
  -c:v libx264 -profile:v high -level 4.1 -pix_fmt yuv420p \
  -crf 21 -movflags +faststart \
  -c:a aac -b:a 160k -ar 48000 \
  ios-ready.mp4
```

---

## 3. Reviewing Renders from iOS / iPadOS

If your agent runs on a Mac, Linux box, or Windows/WSL2 host:
- **Contact-sheet previews:** Have the agent run `python3 scripts/stitch-sheet.py /tmp/qa.jpg frames/*.png` so you can review a full 9-frame grid on your phone in ~200 KB.
- **Mobile playback:** Always encode review cuts with `-pix_fmt yuv420p -movflags +faststart` so they stream immediately on iOS over Tailscale, SSH, or chat apps.
