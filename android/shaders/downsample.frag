#version 450
#extension GL_GOOGLE_include_directive : require
#include "post_common.glsl"
layout(set = 0, binding = 0) uniform sampler2D src;
void main() {
    vec2 t = vec2(Q.texelX, Q.texelY);
    vec4 c = texture(src, vUv + t * vec2(-1, -1)) + texture(src, vUv + t * vec2(1, -1))
           + texture(src, vUv + t * vec2(-1, 1)) + texture(src, vUv + t * vec2(1, 1));
    outColor = c * 0.25f;
}
