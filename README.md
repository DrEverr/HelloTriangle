# HelloTriangle

A rotating, color-interpolated equilateral triangle rendered using **Swift** and **Metal 4** on macOS.

![HelloTriangle screenshot](screenshot.png)

## What was built

- A macOS SwiftUI app that renders a GPU-accelerated triangle at 60fps
- Per-vertex colors (red, green, blue) with barycentric interpolation across the surface
- Continuous rotation driven by a 2×2 transform matrix updated each frame on the CPU and consumed by the vertex shader on the GPU
- Click anywhere in the window to pause/resume rotation — resumes from the exact angle it stopped at

## Stack

| | |
|---|---|
| Language | Swift |
| GPU API | Metal 4 (macOS 26+) |
| Shading Language | MSL (Metal Shading Language) |
| UI | SwiftUI + MetalKit (`MTKView`) |

## Metal 4 specifics

This project uses the new Metal 4 API introduced in macOS 26, which differs from classic Metal in a few key ways:

- `MTL4CommandQueue` and `MTL4CommandBuffer` — command buffers are created from the device, not the queue
- `MTL4ArgumentTable` — replaces `setVertexBuffer`. Buffer GPU addresses are registered in an argument table and the whole table is passed to the shader stage
- `MTL4RenderPipelineDescriptor` + `MTL4Compiler` — pipeline state compilation goes through a dedicated compiler object
- Drawable presentation requires `waitForDrawable` → `commit` → `signalDrawable` → `present` in that order

## Requirements

- macOS 26+
- Xcode 26+
- Apple Silicon (Metal 4)
- Metal Toolchain: `xcodebuild -downloadComponent MetalToolchain`

## Project structure

```
HelloTriangle/
├── HelloTriangleApp.swift   — app entry point
├── ContentView.swift        — SwiftUI root view
├── MetalView.swift          — NSViewRepresentable bridge to MTKView
├── Renderer.swift           — MTKViewDelegate, all rendering logic
└── Shaders.metal            — vertex and fragment shaders (MSL)
```
