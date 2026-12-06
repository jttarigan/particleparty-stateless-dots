#version 450
// dots.frag — capsule falloff, additive into RGBA16F (Dots.metal: dotFragment).
layout(location = 0) in vec2 vUv;
layout(location = 1) in float vHalfLenRatio;
layout(location = 2) in vec4 vColor;
layout(location = 3) in float vSoft;
layout(location = 0) out vec4 outColor;

void main() {
    float dx = max(abs(vUv.x) - vHalfLenRatio, 0.0f);
    float d2 = dx * dx + vUv.y * vUv.y;
    if (vSoft > 0.5f) {
        float core = exp(-d2 * 14.0f) * 1.2f;        // hot centre
        float body = exp(-d2 * 4.0f) * 0.5f;         // the orb
        float halo = exp(-d2 * 1.2f) * 0.12f;        // soft spill
        outColor = vec4(vColor.rgb * (core + body + halo), 1.0f);
        return;
    }
    float core = exp(-d2 * 5.0f);
    float halo = exp(-d2 * 1.3f) * 0.15f;
    outColor = vec4(vColor.rgb * (core + halo), 1.0f);
}
