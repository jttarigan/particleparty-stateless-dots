#version 450
#extension GL_GOOGLE_include_directive : require
#include "post_common.glsl"
layout(set = 0, binding = 0) uniform sampler2D hdr;
layout(set = 0, binding = 1) uniform sampler2D bloomA;
layout(set = 0, binding = 2) uniform sampler2D bloomB;
void main() {
    vec3 c = texture(hdr, vUv).rgb;
    c += texture(bloomA, vUv).rgb * Q.strength * 0.6f;
    c += texture(bloomB, vUv).rgb * Q.strength;
    vec2 v = vUv - 0.5f;
    float vig = 1.0f - Q.vignette * dot(v, v) * 1.5f;
    c = 1.0f - exp(-c * Q.exposure);
    outColor = vec4(c * vig, 1.0f);   // into an sRGB attachment: the hardware encodes, as with Metal's bgra8Unorm_srgb
}
