# ughstudios Godot 4.6.2

Branch `ugh-4.6.2` is stock `4.6.2-stable` plus these changes.

| Area | Change |
| --- | --- |
| `core/object/worker_thread_pool.cpp` | Fixes a hang on quit when only low-priority tasks remain |
| `drivers/metal/` | Fixes shader libraries outliving their driver, compile options shared between deferred stages, and frame storage reused after a fence timeout |
| `core/core_bind.cpp` | Adds `OS.get_review_counters()` on macOS for profiling tools |
| `main/`, `servers/` | Renders offscreen with `--headless --rendering-driver metal` or `vulkan` on macOS |

Plain `--headless` still uses the dummy rasterizer, whatever driver the project
sets. Name a driver on the command line to render without a window.

## Build and install on Apple Silicon

```sh
MOLTENVK=/path/to/MoltenVK/static/MoltenVK.xcframework misc/ugh/build_macos.sh
```

This installs `~/Applications/Godot.app`, which reports `4.6.2.stable.ughstudios`.
The build is arm64 only and leaves out the Compatibility (OpenGL) renderer, C#
and AccessKit.

## Build and install the export templates

```sh
MOLTENVK=/path/to/MoltenVK/static/MoltenVK.xcframework misc/ugh/build_macos_templates.sh
```

This builds release and debug templates for Apple Silicon and Intel, then installs
them as `macos.zip` in the 4.6.2.stable template folder, where every project finds
them. Stock templates already there are kept as `macos-official.zip`. These include
the OpenGL fallback. Metal is Apple Silicon only, so Intel uses Vulkan or OpenGL.
