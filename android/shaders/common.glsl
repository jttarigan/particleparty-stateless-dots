// common.glsl — buffers and shared code of the Vulkan dot shaders (android/). A one-to-one port of
// apple/ParticleParty/Shaders/Dots.metal; the dot model itself is core/include/pp/pp_dotmath.h, the SAME source the Metal
// shaders and the C++ baseline compile (here with PP_GLSL). Bindings follow the Metal buffer indices.
// Buffers are std430 storage buffers (PPFrameParams.colors[16] needs std430's 4-byte array stride; entities exceed the
// 64 KiB uniform limit at 1001 entities). No signed % anywhere (undefined for negative operands without maintenance8).
#extension GL_GOOGLE_include_directive : require
#define PP_GLSL 1
#include "pp/pp_types.h"
#include "pp/pp_render.h"

layout(std430, set = 0, binding = 0) readonly buffer Entities { PPEntity entities[]; };
layout(std430, set = 0, binding = 1) readonly buffer Prims    { PPPrimitive prims[]; };
layout(std430, set = 0, binding = 2) readonly buffer Shapes   { PPShapeDesc shapes[]; };
layout(std430, set = 0, binding = 3) readonly buffer Params   { PPFrameParams P; };
layout(std430, set = 0, binding = 4) readonly buffer Verts    { PPVertex verts[]; };

#include "pp/pp_dotmath.h"
