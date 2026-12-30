# Vulkan Renderer

A small real-time renderer in C++20 and Vulkan 1.3, built by working through Sascha Willems'
[How to Vulkan](https://www.howtovulkan.com) tutorial and then adapting it. It loads Keenan Crane's Spot the cow
from an OBJ file, draws it with a KTX texture, lighting and depth testing, and handles window resizing. It's also
the first step toward realistic fur: the cow is drawn as 32 instances, each pushed a little further out
along the surface normals, with most of each one cut away so that only strands of hair remain.

The whole renderer is one file, [`src/main.cpp`](src/main.cpp). 

![Spot the cow, covered in fur](docs/fur-phase1.png)

*Keenan Crane's Spot model, about 5,900 triangles, drawn as 32 fur shells*

## Features

- **Modern Vulkan 1.3:** dynamic rendering (no render pass or framebuffer objects) and `synchronization2`
  (`vkCmdPipelineBarrier2`, `vkQueueSubmit2`).
- **Buffer device address:** per-frame shader data reaches the shaders as a GPU pointer in a push constant,
  so no uniform buffer descriptors are needed.
- **Descriptor indexing:** textures are bound as one variable-sized array of samplers.
- **Two frames in flight**, each with its own command buffer, fence and shader data buffer, so the CPU
  records the next frame while the GPU draws the current one.
- **Swap chain recreation** on resize. The pipeline survives because viewport and scissor are dynamic state.
- **Smooth normals** computed at load time, since `spot.obj` doesn't include any: each triangle's face normal is
  added to its corners and the totals are normalized.
- **Fur shells:** `shader.vert` draws each instance as one shell, offset along the normal by its height.
  `shader.frag` gives each cell of a UV grid a random hair length and discards everything outside the hair, which
  narrows toward its tip. Roots are darkened to fake self-shadowing.
- **GLSL shaders** compiled to SPIR-V by `glslc` as part of the build.

## Design notes

- `renderComplete` semaphores are per swap-chain image, not per frame in flight.
- Memory is allocated with [VMA](https://github.com/GPUOpen-LibrariesAndSDKs/VulkanMemoryAllocator), and Vulkan
  functions are loaded with [volk](https://github.com/zeux/volk).
- **Clip-space conventions:** GLM is set to Vulkan's 0..1 depth range, and Y is flipped when the model is loaded
  to match Vulkan's Y-down clip space.

## Building (Windows)

The project builds with GCC from [MSYS2](https://www.msys2.org) (UCRT64) and Ninja. CMake downloads and builds
the other libraries itself the first time you configure.

### Requirements

- **[Vulkan SDK](https://vulkan.lunarg.com)** 1.3 or newer (tested with 1.4.363.1). The build uses its `glslc`
  shader compiler, and debugging uses its validation layer. The installer sets `VULKAN_SDK`; open a new
  terminal after installing it.
- **[CMake](https://cmake.org)** 3.25 or newer, installed for Windows.
- **[Git](https://git-scm.com)**, which CMake uses to download the libraries.
- **GCC and Ninja from MSYS2.** 
- A GPU/driver that support **Vulkan 1.3**.

### Build and run

Run everything from the repo root; the program loads `assets/` relative to the current folder.

```powershell
cmake --preset debug          # first time only: downloads the libraries, so it's slow
cmake --build --preset debug  # also recompiles changed shaders
.\build\debug\bin\vulkanTutorial.exe
```

For an optimized build, replace `debug` with `release` in all three. If you have more than one GPU, pass its index
to choose one, e.g. `vulkanTutorial.exe 1`.

## What's next

Next I'm implementing **fur in the style of *Shadow of the Colossus***: shell texturing with fins at the silhouette,
following [Lengyel et al. 2001, "Real-Time Fur over Arbitrary Surfaces"](https://www.hhoppe.com/fur.pdf).
The strands are in place. Live controls, hair lighting, a noise texture with soft edges, and the fins come next; see
[the plan](docs/fur-plan.txt).

## How this was built

following [vulkan-tutorial.com](https://vulkan-tutorial.com) and then moving to Vulkan 1.3 features. This version
starts from Sascha Willems' How to Vulkan tutorial code. I used Claude as a tutor and code reviewer.

## Credits

- Tutorial code by Sascha Willems, [How to Vulkan](https://www.howtovulkan.com), MIT license.
- Spot model and texture by [Keenan Crane](https://www.cs.cmu.edu/~kmcrane/Projects/ModelRepository/), public domain.
- [SDL](https://www.libsdl.org), [volk](https://github.com/zeux/volk),
  [Vulkan Memory Allocator](https://github.com/GPUOpen-LibrariesAndSDKs/VulkanMemoryAllocator),
  [GLM](https://github.com/g-truc/glm), [tinyobjloader](https://github.com/tinyobjloader/tinyobjloader),
  [KTX-Software](https://github.com/KhronosGroup/KTX-Software).
