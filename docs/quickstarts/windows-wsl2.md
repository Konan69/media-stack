# Quickstart: Windows & WSL2

If you run agents in **WSL2** on a Windows machine with a discrete GPU (NVIDIA/AMD):

- **WSL2 Vulkan** exposes software `llvmpipe`, while **native Windows Vulkan** hits your real GPU.
- **WSL2 CUDA** works directly inside Linux venvs (great for Earshot audio QA).
- **Node/Python/FFmpeg** work natively inside WSL2 (great for HyperFrames, TakeOne, `stitch-sheet.py`).

## 1. Install Agent Skills (in WSL2)

```bash
./scripts/install-skills.sh
```

## 2. FFrames on Native Windows Vulkan (`scripts/fframes-win`)

Install on **Windows** (PowerShell):
1. [Rustup](https://rustup.rs) + Visual Studio Build Tools (C++ workload)
2. `cargo install --locked cargo-fframes`
3. [LLVM](https://releases.llvm.org/) (`C:\Program Files\LLVM\bin\libclang.dll`)
4. Shared FFmpeg build (e.g. `gyan.dev` `ffmpeg-release-full-shared`), extracted to `%USERPROFILE%\tools\ffmpeg-shared`

Then from **WSL2**, add `scripts/fframes-win` to your `PATH` (or invoke it directly):

```bash
export FFMPEG_DIR_WIN='C:\Users\<you>\tools\ffmpeg-shared' # optional if using default
./scripts/fframes-win doctor
./scripts/fframes-win new demo /mnt/c/Users/<you>/Videos/demo
./scripts/fframes-win build /mnt/c/Users/<you>/Videos/demo
./scripts/fframes-win run /mnt/c/Users/<you>/Videos/demo render 0s..5s --draft
```

**Tips:**
- Always keep FFrames crates on Windows NTFS (`/mnt/c/...`), never on WSL `/home` or `/tmp` (avoids 9p filesystem overhead).
- Prefer default `libx264` over `--nvenc` if you see faster wall-clock throughput on your GPU.
- Keep iterative scene edits in `src/lib.rs` for fast incremental release rebuilds.

## 3. Baku (`ba.exe`)

Install the Windows release of [`anomalyco/baku`](https://github.com/anomalyco/baku) on NTFS, symlink `ba.exe` into `~/bin/ba`, pass Windows paths (`C:\...`) to `ba`, and verify GPU with `session.ping --init_gpu true`.

## 4. Earshot CUDA Venv (in WSL2)

```bash
uv venv ~/.venvs/earshot-gpu
source ~/.venvs/earshot-gpu/bin/activate
uv pip install torch --index-url https://download.pytorch.org/whl/cu128
uv pip install "earshot[listen,mcp] @ git+https://github.com/Leonxlnx/earshot"
```

Verify CUDA:
```bash
python3 -c "from earshot.models import ast; m=ast.get(); print(m.model.device, m.torch.cuda.get_device_name(m.model.device))"
```
