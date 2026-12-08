cmake_minimum_required(VERSION 3.25)
project(vulkanTutorial LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

include(FetchContent)

# Put the exe and all library DLLs in one folder so it runs without PATH tweaks
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/bin)
set(FETCHCONTENT_QUIET OFF)

# Vulkan headers (so the project builds even without the Vulkan SDK installed)
FetchContent_Declare(VulkanHeaders
    GIT_REPOSITORY https://github.com/KhronosGroup/Vulkan-Headers.git
    GIT_TAG v1.4.335
    GIT_SHALLOW TRUE)

# SDL - windowing and input
set(SDL_SHARED OFF CACHE BOOL "" FORCE)
set(SDL_STATIC ON CACHE BOOL "" FORCE)
set(SDL_TEST_LIBRARY OFF CACHE BOOL "" FORCE)
FetchContent_Declare(SDL3
    GIT_REPOSITORY https://github.com/libsdl-org/SDL.git
    GIT_TAG release-3.2.28
    GIT_SHALLOW TRUE)

# Volk - Vulkan meta-loader
FetchContent_Declare(volk
    GIT_REPOSITORY https://github.com/zeux/volk.git
    GIT_TAG vulkan-sdk-1.4.335.0
    GIT_SHALLOW TRUE)

# VMA - Vulkan Memory Allocator
FetchContent_Declare(VulkanMemoryAllocator
    GIT_REPOSITORY https://github.com/GPUOpen-LibrariesAndSDKs/VulkanMemoryAllocator.git
    GIT_TAG v3.3.0
    GIT_SHALLOW TRUE)

# glm - math
set(GLM_BUILD_TESTS OFF CACHE BOOL "" FORCE)
FetchContent_Declare(glm
    GIT_REPOSITORY https://github.com/g-truc/glm.git
    GIT_TAG 1.0.2
    GIT_SHALLOW TRUE)

# tinyobjloader - .obj loader
FetchContent_Declare(tinyobjloader
    GIT_REPOSITORY https://github.com/tinyobjloader/tinyobjloader.git
    GIT_TAG v2.0.0rc13
    GIT_SHALLOW TRUE)

# KTX-Software - KTX texture loader (library only)
set(KTX_FEATURE_TESTS OFF CACHE BOOL "" FORCE)
set(KTX_FEATURE_TOOLS OFF CACHE BOOL "" FORCE)  # ON builds toktx (PNG -> .ktx); some other KTX tools fail with MinGW
set(KTX_FEATURE_DOC OFF CACHE BOOL "" FORCE)
set(KTX_FEATURE_GL_UPLOAD OFF CACHE BOOL "" FORCE)
set(KTX_FEATURE_VK_UPLOAD ON CACHE BOOL "" FORCE)  # provides ktxTexture_GetVkFormat
set(KTX_FEATURE_STATIC_LIBRARY ON CACHE BOOL "" FORCE)
set(KTX_FEATURE_LOADTEST_APPS "" CACHE STRING "" FORCE)
FetchContent_Declare(ktx
    GIT_REPOSITORY https://github.com/KhronosGroup/KTX-Software.git
    GIT_TAG v4.4.2
    GIT_SHALLOW TRUE)

FetchContent_MakeAvailable(VulkanHeaders SDL3 volk VulkanMemoryAllocator glm tinyobjloader ktx)

add_executable(${PROJECT_NAME} src/main.cpp)
target_link_libraries(${PROJECT_NAME} PRIVATE
    Vulkan::Headers
    SDL3::SDL3
    volk::volk_headers
    GPUOpen::VulkanMemoryAllocator
    glm::glm
    tinyobjloader
    ktx)
target_compile_definitions(${PROJECT_NAME} PRIVATE VK_NO_PROTOTYPES)

# The tutorial includes <volk/volk.h> and <vma/vk_mem_alloc.h> (the Vulkan SDK's layout).
# Mirror the fetched headers into that layout so those includes work.
set(COMPAT_INCLUDE ${CMAKE_BINARY_DIR}/compat_include)
file(COPY ${volk_SOURCE_DIR}/volk.h DESTINATION ${COMPAT_INCLUDE}/volk)
file(COPY ${vulkanmemoryallocator_SOURCE_DIR}/include/vk_mem_alloc.h DESTINATION ${COMPAT_INCLUDE}/vma)

target_include_directories(${PROJECT_NAME} PRIVATE ${COMPAT_INCLUDE})

# Compile the GLSL shaders to SPIR-V with glslc from the Vulkan SDK.
# assets/shader.vert -> assets/shader.vert.spv, assets/shader.frag -> assets/shader.frag.spv
if(NOT DEFINED ENV{VULKAN_SDK})
    message(FATAL_ERROR "VULKAN_SDK is not set: install the Vulkan SDK and restart your terminal")
endif()
file(TO_CMAKE_PATH "$ENV{VULKAN_SDK}" VULKAN_SDK_DIR)
find_program(GLSLC glslc HINTS ${VULKAN_SDK_DIR}/Bin REQUIRED)
set(SHADER_SPV)
foreach(stage vert frag)
    set(src ${CMAKE_SOURCE_DIR}/assets/shader.${stage})
    set(spv ${CMAKE_SOURCE_DIR}/assets/shader.${stage}.spv)
    add_custom_command(OUTPUT ${spv}
        COMMAND ${GLSLC} --target-env=vulkan1.3 ${src} -o ${spv}
        DEPENDS ${src}
        COMMENT "Compiling shader.${stage}")
    list(APPEND SHADER_SPV ${spv})
endforeach()
add_custom_target(shaders DEPENDS ${SHADER_SPV})
add_dependencies(${PROJECT_NAME} shaders)

# Copy any library DLLs (e.g. libktx.dll) next to the exe
add_custom_command(TARGET ${PROJECT_NAME} POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy_if_different $<TARGET_RUNTIME_DLLS:${PROJECT_NAME}> $<TARGET_FILE_DIR:${PROJECT_NAME}>
    COMMAND_EXPAND_LISTS)
if(MINGW)
    # Bundle the GCC runtime into the exe so it does not need MSYS2 DLLs on PATH
    target_link_options(${PROJECT_NAME} PRIVATE -static)
endif()
