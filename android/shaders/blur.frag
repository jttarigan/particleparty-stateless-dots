#version 450
#extension GL_GOOGLE_include_directive : require
#include "post_common.glsl"
layout(set = 0, binding = 0) uniform sampler2D src;
void main() {
    const float w[5] = float[5](0.2270270270f, 0.1945945946f, 0.1216216216f, 0.0540540541f, 0.0162162162f);
    vec2 stp = vec2(Q.dirX * Q.texelX, Q.dirY * Q.texelY);
    vec4 c = texture(src, vUv) * w[0];
    for (int i = 1; i < 5; ++i) {
        c += texture(src, vUv + stp * float(i)) * w[i];
        c += texture(src, vUv - stp * float(i)) * w[i];
    }
    outColor = c;
}
