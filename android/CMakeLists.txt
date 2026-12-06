# ParticleParty Android (NativeActivity, Vulkan). Built by build.sh; not a Gradle project.
cmake_minimum_required(VERSION 3.22)
project(particleparty CXX C)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(PP_ROOT ${CMAKE_CURRENT_SOURCE_DIR}/..)
set(PP_GEN_DIR "" CACHE PATH "folder with the generated shaders_spv.h")
set(PP_BUILD_STRING "dev" CACHE STRING "build stamp")

add_library(native_app_glue STATIC ${ANDROID_NDK}/sources/android/native_app_glue/android_native_app_glue.c)
target_include_directories(native_app_glue PUBLIC ${ANDROID_NDK}/sources/android/native_app_glue)

# the simulation core and the CPU baseline: the Apple build's flags (-O3, no FMA contraction)
file(GLOB PP_CORE_SRC ${PP_ROOT}/core/src/*.cpp)
add_library(ppcore STATIC ${PP_CORE_SRC} ${PP_ROOT}/core/baselines/dots_cpu.cpp)
target_include_directories(ppcore PUBLIC ${PP_ROOT}/core/include)
target_compile_options(ppcore PRIVATE -O3 -ffp-contract=off)

add_library(particleparty SHARED
    src/main.cpp src/platform.cpp src/vk_renderer.cpp src/bench.cpp src/headless.cpp)
target_include_directories(particleparty PRIVATE src ${PP_GEN_DIR})
target_compile_options(particleparty PRIVATE -O2 -Wall -Wextra -Wno-unused-parameter -Wno-missing-field-initializers)
target_compile_definitions(particleparty PRIVATE PP_BUILD_STRING="${PP_BUILD_STRING}" __ANDROID_UNAVAILABLE_SYMBOLS_ARE_WEAK__)
# keep ANativeActivity_onCreate exported from the glue
set_target_properties(particleparty PROPERTIES LINK_FLAGS "-u ANativeActivity_onCreate")
target_link_libraries(particleparty native_app_glue ppcore vulkan android log z)
