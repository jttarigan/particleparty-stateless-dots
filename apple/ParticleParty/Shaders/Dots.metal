// Dots.metal — dot rendering. The dot model itself (the stateless function and the stateful baselines' integration
// step) is pp/pp_dotmath.h, compiled here as MSL and in core/baselines as C++, so every method shares one source.
//   dotVertex      : method stateless. Every dot's position is a pure function of its entity record, its index and the
//                    time (two evaluations: now and trailDt ago for the trail), so the CPU never touches dots.
//   dotIntegrate   : method compute. One thread per dot steps its PPDotState in place (the GPU-stateful baseline).
//   dotVertexState : methods cpu and compute. Reads the dot's PPDotState (written by the CPU or by dotIntegrate).
#include <metal_stdlib>
#include "ShaderTypes.h"
#include "pp/pp_dotmath.h"
using namespace metal;

struct DotVarying {
    float4 position [[position]];
    float2 uv;
    float halfLenRatio;
    float4 color;
    float soft;        // 1 = the orb: a wide, soft falloff
};

// the player's orb: dot 0, a soft glowing sphere at the centre that brightens while absorbing (every method)
static DotVarying orbVertex(uint vid, constant PPEntity& e, constant PPFrameParams& P) {
    DotVarying o;
    float size = P.dotSize * 7.0f * (1.0f + 0.25f * e.glow);
    float cx = (vid & 1u) ? 1.0f : -1.0f;
    float cy = (vid & 2u) ? 1.0f : -1.0f;
    float2 wp = float2(e.x, e.y) + float2(cx, cy) * size;
    o.position = float4(wp.x * P.ppu * 2.0f / P.viewW, wp.y * P.ppu * 2.0f / P.viewH, 0.0f, 1.0f);
    o.uv = float2(cx, cy);
    o.halfLenRatio = 0.0f;
    o.soft = 1.0f;
    float3 col = float3(P.colors[12], P.colors[13], P.colors[14]);
    o.color = float4(col * P.intensity * (0.9f + 1.4f * e.glow), 1.0f);
    return o;
}


vertex DotVarying dotVertex(uint vid [[vertex_id]], uint iid [[instance_id]],
                            constant PPEntity* entities [[buffer(0)]],
                            constant PPPrimitive* prims [[buffer(1)]],
                            constant PPShapeDesc* shapes [[buffer(2)]],
                            constant PPFrameParams& P [[buffer(3)]],
                            constant PPVertex* verts [[buffer(4)]]) {
    uint ei = iid / P.maxDots, dot = iid % P.maxDots;
    DotVarying o;
    o.uv = float2(0.0f); o.halfLenRatio = 0.0f; o.color = float4(0.0f); o.soft = 0.0f;
    if (ei >= P.entityCount) { o.position = float4(0.0f, 0.0f, 2.0f, 1.0f); return o; }
    constant PPEntity& e = entities[ei];
    if (dot >= e.dotCount) { o.position = float4(0.0f, 0.0f, 2.0f, 1.0f); return o; }

    if (e.kind == PP_KIND_PLAYER && dot == 0u) return orbVertex(vid, e, P);

    PPDotSample s0 = pp_dot_sample(e, dot, P.time, P, prims, shapes, verts);
    PPDotSample s1 = pp_dot_sample(e, dot, P.time - P.trailDt, P, prims, shapes, verts);
    float2 delta = s0.pos - s1.pos;
    float len = length(delta);
    float2 dir = len > 1e-6f ? delta / len : float2(1.0f, 0.0f);
    float2 perp = float2(-dir.y, dir.x);

    float kindMul = e.kind == PP_KIND_BULLET ? 0.7f : (e.kind == PP_KIND_PICKUP ? 0.8f : (e.kind == PP_KIND_MOTE ? 0.85f : 1.0f));
    float size = P.dotSize * kindMul * s0.size * (0.75f + 0.25f * sqrt(max(e.scale, 0.1f)));
    float trail = min(len * P.trailScale, size * 3.0f);
    float ax = size + trail;

    float cx = (vid & 1u) ? 1.0f : -1.0f;
    float cy = (vid & 2u) ? 1.0f : -1.0f;
    float2 wp = s0.pos + dir * (ax * cx) + perp * (size * cy);
    float2 clip = float2(wp.x * P.ppu * 2.0f / P.viewW, wp.y * P.ppu * 2.0f / P.viewH);
    o.position = float4(clip, 0.0f, 1.0f);
    o.uv = float2(cx * (ax / size), cy);
    o.halfLenRatio = trail / size;

    uint tier = min(e.tier, 3u);
    float3 col = float3(P.colors[tier * 4u], P.colors[tier * 4u + 1u], P.colors[tier * 4u + 2u]);
    if (s0.accent > 0.5f) col = float3(0.45f, 0.8f, 1.0f);
    float hpDim = e.kind == PP_KIND_MOTE ? 1.4f * smoothstep(0.0f, 0.3f, e.hp01) : 0.7f + 0.3f * e.hp01;
    o.color = float4(col * P.intensity * s0.alpha * hpDim * (1.0f + P.hitFlash * s0.flash), s0.alpha);
    return o;
}

// ---- the stateful baselines: compute kernel (method compute) and the vertex shader that reads dot records ----
kernel void dotIntegrate(uint gid [[thread_position_in_grid]],
                         constant PPEntity* entities [[buffer(0)]],
                         constant PPPrimitive* prims [[buffer(1)]],
                         constant PPShapeDesc* shapes [[buffer(2)]],
                         constant PPFrameParams& P [[buffer(3)]],
                         constant PPVertex* verts [[buffer(4)]],
                         device PPDotState* states [[buffer(5)]],
                         constant PPDotRange* ranges [[buffer(6)]]) {
    uint ei = gid / P.maxDots, dot = gid % P.maxDots;
    if (ei >= P.entityCount) return;
    PPDotRange r = ranges[ei];
    if (dot >= r.count) return;
    constant PPEntity& e = entities[ei];
    if (e.kind == PP_KIND_PLAYER && dot == 0u) return;   // the orb is drawn from the record
    PPDotState s = states[r.first + dot];
    pp_dot_step(s, e, dot, r.gen, P, prims, shapes, verts);
    states[r.first + dot] = s;
}

vertex DotVarying dotVertexState(uint vid [[vertex_id]], uint iid [[instance_id]],
                                 constant PPEntity* entities [[buffer(0)]],
                                 constant PPFrameParams& P [[buffer(3)]],
                                 constant PPDotState* states [[buffer(5)]],
                                 constant PPDotRange* ranges [[buffer(6)]]) {
    uint ei = iid / P.maxDots, dot = iid % P.maxDots;
    DotVarying o;
    o.uv = float2(0.0f); o.halfLenRatio = 0.0f; o.color = float4(0.0f); o.soft = 0.0f;
    if (ei >= P.entityCount) { o.position = float4(0.0f, 0.0f, 2.0f, 1.0f); return o; }
    constant PPEntity& e = entities[ei];
    PPDotRange r = ranges[ei];
    if (dot >= r.count) { o.position = float4(0.0f, 0.0f, 2.0f, 1.0f); return o; }
    if (e.kind == PP_KIND_PLAYER && dot == 0u) return orbVertex(vid, e, P);

    PPDotState s = states[r.first + dot];
    float2 pos = float2(s.x, s.y);
    float2 delta = float2(s.vx, s.vy) * P.trailDt;   // the trail: where the dot was trailDt ago, to first order
    float len = length(delta);
    float2 dir = len > 1e-6f ? delta / len : float2(1.0f, 0.0f);
    float2 perp = float2(-dir.y, dir.x);

    float kindMul = e.kind == PP_KIND_BULLET ? 0.7f : (e.kind == PP_KIND_PICKUP ? 0.8f : (e.kind == PP_KIND_MOTE ? 0.85f : 1.0f));
    float size = P.dotSize * kindMul * s.size * (0.75f + 0.25f * sqrt(max(e.scale, 0.1f)));
    float trail = min(len * P.trailScale, size * 3.0f);
    float ax = size + trail;

    float cx = (vid & 1u) ? 1.0f : -1.0f;
    float cy = (vid & 2u) ? 1.0f : -1.0f;
    float2 wp = pos + dir * (ax * cx) + perp * (size * cy);
    float2 clip = float2(wp.x * P.ppu * 2.0f / P.viewW, wp.y * P.ppu * 2.0f / P.viewH);
    o.position = float4(clip, 0.0f, 1.0f);
    o.uv = float2(cx * (ax / size), cy);
    o.halfLenRatio = trail / size;

    uint tier = min(e.tier, 3u);
    float3 col = float3(P.colors[tier * 4u], P.colors[tier * 4u + 1u], P.colors[tier * 4u + 2u]);
    if (s.accent > 0.5f) col = float3(0.45f, 0.8f, 1.0f);
    float hpDim = e.kind == PP_KIND_MOTE ? 1.4f * smoothstep(0.0f, 0.3f, e.hp01) : 0.7f + 0.3f * e.hp01;
    o.color = float4(col * P.intensity * s.alpha * hpDim * (1.0f + P.hitFlash * s.flash), s.alpha);
    return o;
}

fragment float4 dotFragment(DotVarying in [[stage_in]]) {
    float dx = max(abs(in.uv.x) - in.halfLenRatio, 0.0f);
    float d2 = dx * dx + in.uv.y * in.uv.y;
    if (in.soft > 0.5f) {
        float core = exp(-d2 * 14.0f) * 1.2f;        // hot centre
        float body = exp(-d2 * 4.0f) * 0.5f;         // the orb
        float halo = exp(-d2 * 1.2f) * 0.12f;        // soft spill
        return float4(in.color.rgb * (core + body + halo), 1.0f);
    }
    float core = exp(-d2 * 5.0f);
    float halo = exp(-d2 * 1.3f) * 0.15f;
    return float4(in.color.rgb * (core + halo), 1.0f);
}

// ---- post: fullscreen triangle, downsample, blur, composite ----
struct PostVarying { float4 position [[position]]; float2 uv; };

vertex PostVarying postVertex(uint vid [[vertex_id]]) {
    float2 p = float2((vid == 1) ? 3.0f : -1.0f, (vid == 2) ? 3.0f : -1.0f);
    PostVarying o; o.position = float4(p, 0.0f, 1.0f); o.uv = float2(p.x * 0.5f + 0.5f, 0.5f - p.y * 0.5f); return o;
}

constexpr sampler linearClamp(filter::linear, address::clamp_to_edge);

fragment float4 downsampleFragment(PostVarying in [[stage_in]], texture2d<float> src [[texture(0)]], constant PPPostParams& Q [[buffer(0)]]) {
    float2 t = float2(Q.texelX, Q.texelY);
    float4 c = src.sample(linearClamp, in.uv + t * float2(-1, -1)) + src.sample(linearClamp, in.uv + t * float2(1, -1))
             + src.sample(linearClamp, in.uv + t * float2(-1, 1)) + src.sample(linearClamp, in.uv + t * float2(1, 1));
    return c * 0.25f;
}

fragment float4 blurFragment(PostVarying in [[stage_in]], texture2d<float> src [[texture(0)]], constant PPPostParams& Q [[buffer(0)]]) {
    const float w[5] = { 0.2270270270f, 0.1945945946f, 0.1216216216f, 0.0540540541f, 0.0162162162f };
    float2 step = float2(Q.dirX * Q.texelX, Q.dirY * Q.texelY);
    float4 c = src.sample(linearClamp, in.uv) * w[0];
    for (int i = 1; i < 5; ++i) {
        c += src.sample(linearClamp, in.uv + step * float(i)) * w[i];
        c += src.sample(linearClamp, in.uv - step * float(i)) * w[i];
    }
    return c;
}

fragment float4 compositeFragment(PostVarying in [[stage_in]], texture2d<float> hdr [[texture(0)]],
                                  texture2d<float> bloomA [[texture(1)]], texture2d<float> bloomB [[texture(2)]],
                                  constant PPPostParams& Q [[buffer(0)]]) {
    float3 c = hdr.sample(linearClamp, in.uv).rgb;
    c += bloomA.sample(linearClamp, in.uv).rgb * Q.strength * 0.6f;
    c += bloomB.sample(linearClamp, in.uv).rgb * Q.strength;
    float2 v = in.uv - 0.5f;
    float vig = 1.0f - Q.vignette * dot(v, v) * 1.5f;
    c = 1.0f - exp(-c * Q.exposure);
    return float4(c * vig, 1.0f);
}
