// dot_common.glsl — the vertex outputs and the orb, shared by dots.vert and dots_state.vert (Dots.metal: DotVarying, orbVertex).
layout(location = 0) out vec2 vUv;
layout(location = 1) out float vHalfLenRatio;
layout(location = 2) out vec4 vColor;
layout(location = 3) out float vSoft;

void hideVertex() { gl_Position = vec4(0.0, 0.0, 2.0, 1.0); vUv = vec2(0.0); vHalfLenRatio = 0.0; vColor = vec4(0.0); vSoft = 0.0; }

// the player's orb: dot 0, a soft glowing sphere at the centre that brightens while absorbing (every method)
void orbVertex(uint vid, PPEntity e) {
    float size = P.dotSize * 7.0f * (1.0f + 0.25f * e.glow);
    float cx = (vid & 1u) != 0u ? 1.0f : -1.0f;
    float cy = (vid & 2u) != 0u ? 1.0f : -1.0f;
    vec2 wp = vec2(e.x, e.y) + vec2(cx, cy) * size;
    gl_Position = vec4(wp.x * P.ppu * 2.0f / P.viewW, wp.y * P.ppu * 2.0f / P.viewH, 0.0f, 1.0f);
    vUv = vec2(cx, cy);
    vHalfLenRatio = 0.0f;
    vSoft = 1.0f;
    vec3 col = vec3(P.colors[12], P.colors[13], P.colors[14]);
    vColor = vec4(col * P.intensity * (0.9f + 1.4f * e.glow), 1.0f);
}

// the quad of one dot at `pos`, moving along `delta` (shared tail of dotVertex and dotVertexState)
void dotQuad(uint vid, PPEntity e, vec2 pos, vec2 delta, float dsize, float alpha, float accent, float flash) {
    float len = length(delta);
    vec2 dir = len > 1e-6f ? delta / len : vec2(1.0f, 0.0f);
    vec2 perp = vec2(-dir.y, dir.x);

    float kindMul = e.kind == PP_KIND_BULLET ? 0.7f : (e.kind == PP_KIND_PICKUP ? 0.8f : (e.kind == PP_KIND_MOTE ? 0.85f : 1.0f));
    float size = P.dotSize * kindMul * dsize * (0.75f + 0.25f * sqrt(max(e.scale, 0.1f)));
    float trail = min(len * P.trailScale, size * 3.0f);
    float ax = size + trail;

    float cx = (vid & 1u) != 0u ? 1.0f : -1.0f;
    float cy = (vid & 2u) != 0u ? 1.0f : -1.0f;
    vec2 wp = pos + dir * (ax * cx) + perp * (size * cy);
    vec2 clip = vec2(wp.x * P.ppu * 2.0f / P.viewW, wp.y * P.ppu * 2.0f / P.viewH);
    gl_Position = vec4(clip, 0.0f, 1.0f);
    vUv = vec2(cx * (ax / size), cy);
    vHalfLenRatio = trail / size;
    vSoft = 0.0f;

    uint tier = min(e.tier, 3u);
    vec3 col = vec3(P.colors[tier * 4u], P.colors[tier * 4u + 1u], P.colors[tier * 4u + 2u]);
    if (accent > 0.5f) col = vec3(0.45f, 0.8f, 1.0f);
    float hpDim = e.kind == PP_KIND_MOTE ? 1.4f * smoothstep(0.0f, 0.3f, e.hp01) : 0.7f + 0.3f * e.hp01;
    vColor = vec4(col * P.intensity * alpha * hpDim * (1.0f + P.hitFlash * flash), alpha);
}
