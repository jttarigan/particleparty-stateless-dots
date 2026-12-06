// ShaderTypes.h — per-frame parameters shared by Swift and the Metal shaders. The structs the C++ side also needs
// (PPFrameParams, PPDotState, PPDotRange) live in pp/pp_render.h; only the post-processing params are Metal-only.
#ifndef PP_SHADER_TYPES_H
#define PP_SHADER_TYPES_H
#include "pp/pp_types.h"
#include "pp/pp_render.h"

typedef struct PPPostParams {
    float texelX, texelY, strength, exposure;
    float dirX, dirY, vignette, pad0;
} PPPostParams;

#endif
