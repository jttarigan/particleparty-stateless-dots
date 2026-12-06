// pp_dotmath.h — the dot model, one source compiled as Metal Shading Language (Dots.metal), as C++ (dots_cpu.cpp) and as
// GLSL for Vulkan (android/).
//
//   pp_dot_sample : the STATELESS model of the paper. A dot's position, alpha and size are a pure function of
//                   (entity record, dot index, time): scattered spawn -> assembly onto the shape's flow path -> flow along it
//                   with deviation and strays -> hit pushes -> death burst. No per-dot memory anywhere.
//   pp_dot_step   : the STATEFUL baselines (evaluation 2). The same track (pp_dot_target, the same flow function) but each
//                   dot keeps position and velocity and is integrated once per frame: a spring follows the moving track
//                   point, hits are one-time impulses, death is a ballistic phase. The CPU baseline runs it on the CPU,
//                   the compute baseline runs it in a kernel; the vertex shader then only reads the record.
//
// MSL, C++ and GLSL (android/, PP_GLSL) differ only in address spaces, in how tables and records are passed and in where
// the vector type and the math functions come from; the macros below cover that. Keep this header free of anything one
// of the three cannot compile (e.g. GLSL keywords such as `out` as names).
#ifndef PP_DOTMATH_H
#define PP_DOTMATH_H
#include "pp_types.h"
#include "pp_render.h"

#if defined(PP_GLSL)
// GLSL 450 (Vulkan, android/): structs are passed by value, the tables are the global buffers prims/shapes/verts.
#define float2 vec2
#define PP_FN
#define PP_CREF(T) in T
#define PP_TREF(T) in T
#define PP_MREF(T) inout T
#define PP_VERTS_P
#define PP_VERTS_A
#define PP_TABLES_P
#define PP_TABLES_A
#define PP_NS_BEGIN
#define PP_NS_END
#elif defined(__METAL_VERSION__)
#include <metal_stdlib>
using namespace metal;
#define PP_FN static inline
#define PP_CREF(T) constant T&
#define PP_TREF(T) thread const T&
#define PP_MREF(T) thread T&
#define PP_VERTS_P constant PPVertex* verts,
#define PP_VERTS_A verts,
#define PP_TABLES_P , constant PPPrimitive* prims, constant PPShapeDesc* shapes, constant PPVertex* verts
#define PP_TABLES_A , prims, shapes, verts
#define PP_NS_BEGIN
#define PP_NS_END
#else
#include <cmath>
#include <algorithm>
#define PP_FN static inline
#define PP_CREF(T) const T&
#define PP_TREF(T) const T&
#define PP_MREF(T) T&
#define PP_VERTS_P const PPVertex* verts,
#define PP_VERTS_A verts,
#define PP_TABLES_P , const PPPrimitive* prims, const PPShapeDesc* shapes, const PPVertex* verts
#define PP_TABLES_A , prims, shapes, verts
#define PP_NS_BEGIN namespace ppdot {
#define PP_NS_END }
namespace ppdot {
typedef unsigned int uint;
struct float2 {
    float x, y;
    float2() : x(0.0f), y(0.0f) {}
    explicit float2(float v) : x(v), y(v) {}
    float2(float a, float b) : x(a), y(b) {}
};
inline float2 operator+(float2 a, float2 b) { return float2(a.x + b.x, a.y + b.y); }
inline float2 operator-(float2 a, float2 b) { return float2(a.x - b.x, a.y - b.y); }
inline float2 operator-(float2 a) { return float2(-a.x, -a.y); }
inline float2 operator*(float2 a, float2 b) { return float2(a.x * b.x, a.y * b.y); }
inline float2 operator*(float2 a, float s) { return float2(a.x * s, a.y * s); }
inline float2 operator*(float s, float2 a) { return float2(a.x * s, a.y * s); }
inline float2 operator/(float2 a, float s) { return float2(a.x / s, a.y / s); }
inline float2& operator+=(float2& a, float2 b) { a.x += b.x; a.y += b.y; return a; }
inline float2& operator-=(float2& a, float2 b) { a.x -= b.x; a.y -= b.y; return a; }
inline float2& operator*=(float2& a, float s) { a.x *= s; a.y *= s; return a; }
using std::cos; using std::sin; using std::exp; using std::pow; using std::sqrt; using std::floor;
using std::max; using std::min;
inline float fract(float x) { return x - std::floor(x); }
inline float clamp(float x, float a, float b) { return x < a ? a : (x > b ? b : x); }
inline float mix(float a, float b, float t) { return a + (b - a) * t; }
inline float2 mix(float2 a, float2 b, float t) { return a + (b - a) * t; }
inline float smoothstep(float e0, float e1, float x) { float t = clamp((x - e0) / (e1 - e0), 0.0f, 1.0f); return t * t * (3.0f - 2.0f * t); }
inline float dot(float2 a, float2 b) { return a.x * b.x + a.y * b.y; }
inline float length(float2 a) { return std::sqrt(a.x * a.x + a.y * a.y); }
inline float2 normalize(float2 a) { float l = length(a); return l > 0.0f ? a / l : float2(0.0f, 0.0f); }
}
#endif

PP_NS_BEGIN

#define PP_TWO_PI 6.28318530717958647692f
#define PP_PI 3.14159265358979323846f

PP_FN uint pp_hash_u(uint x) { x ^= x >> 16; x *= 0x7feb352dU; x ^= x >> 15; x *= 0x846ca68bU; x ^= x >> 16; return x; }
PP_FN float pp_hash_f(uint x) { return float(pp_hash_u(x) & 0xffffffu) * (1.0f / 16777216.0f); }

struct PPFlow { float2 pos; float depth; };

// Position of a dot on one primitive's flow path, in shape units. r1..r4 are the dot's own uniform randoms.
PP_FN PPFlow pp_prim_flow(PP_CREF(PPPrimitive) pr, PP_VERTS_P float r1, float r2, float r3, float r4,
                                  float t, PP_CREF(PPFrameParams) P) {
    float dev = 1.0f + P.deviation * (r2 - 0.5f) * 2.0f;
    float theta = r3 * PP_TWO_PI + t * (2.5f + 2.0f * r4) * P.helixSpeedMul;
    float ct = cos(theta);
    float2 c = float2(pr.cx, pr.cy);
    PPFlow f; f.pos = c; f.depth = sin(theta);
    switch (pr.type) {
        case PP_PRIM_CIRCLE: {
            float u = r1 * PP_TWO_PI + pr.flow * t * dev * P.flowMul;
            float rad = pr.a + pr.helix * P.helixMul * ct;
            f.pos = c + float2(cos(u), sin(u)) * rad;
            break;
        }
        case PP_PRIM_DISC: {
            float rho = pr.a * sqrt(max(r1, 0.02f));
            float w = pr.flow * t * dev * P.flowMul / max(rho / pr.a, 0.25f);
            float u = r3 * PP_TWO_PI + w;
            float breathe = 1.0f + 0.06f * sin(t * 2.0f + r4 * PP_TWO_PI);
            f.pos = c + float2(cos(u), sin(u)) * rho * breathe;
            f.depth = 0.5f * ct;
            break;
        }
        case PP_PRIM_POLYGON: {
            int n = max(int(pr.b), 3);
            float side = 2.0f * pr.a * sin(PP_PI / float(n));
            float per = side * float(n);
            float s = fract(r1 + pr.flow * t * dev * P.flowMul / per);
            float fe = s * float(n);
            int e = int(fe);
            float fr = fe - float(e);
            float a0 = pr.rot + PP_TWO_PI * float(e) / float(n), a1 = pr.rot + PP_TWO_PI * float(e + 1) / float(n);
            float2 v0 = c + pr.a * float2(cos(a0), sin(a0)), v1 = c + pr.a * float2(cos(a1), sin(a1));
            float2 dir = normalize(v1 - v0);
            float2 nrm = float2(dir.y, -dir.x);   // outward for a counter-clockwise polygon
            f.pos = mix(v0, v1, fr) + nrm * pr.helix * P.helixMul * ct;
            break;
        }
        default: { // LOOP: closed polyline, walked by cumulative length so dots never jump
            uint v0 = uint(pr.v0), n = max(uint(pr.vcount), 2u);
            float2 first = float2(verts[v0].x, verts[v0].y);
            float2 last = float2(verts[v0 + n - 1].x, verts[v0 + n - 1].y);
            float total = max(verts[v0 + n - 1].cum + length(first - last), 1e-4f);
            float s = fract(r1 + pr.flow * t * dev * P.flowMul / total);
            float d = s * total;
            uint i = 0;
            for (uint k = 1; k < n; ++k) { if (verts[v0 + k].cum <= d) i = k; else break; }
            float2 a = float2(verts[v0 + i].x, verts[v0 + i].y);
            float2 b = (i + 1 < n) ? float2(verts[v0 + i + 1].x, verts[v0 + i + 1].y) : first;
            float len = max(length(b - a), 1e-4f);
            float fr = clamp((d - verts[v0 + i].cum) / len, 0.0f, 1.0f);
            float2 dir = (b - a) / len;
            float2 nrm = float2(-dir.y, dir.x);
            float2 lp = mix(a, b, fr) + nrm * pr.helix * P.helixMul * ct;
            float cr = cos(pr.rot), sr = sin(pr.rot);
            f.pos = c + float2(lp.x * cr - lp.y * sr, lp.x * sr + lp.y * cr);
            break;
        }
    }
    return f;
}

// The dot's own randoms, derived from the entity seed and the dot index (the only "state" a dot has).
struct PPDotRand { uint h; float r0, r1, r2, r3, r4, r5, r6, r7; };
PP_FN PPDotRand pp_dot_rand(PP_CREF(PPEntity) e, uint dot) {
    PPDotRand r;
    r.h = pp_hash_u(e.seed * 0x9E3779B9u + dot * 0x85EBCA6Bu + 0x27d4eb2fu);
    r.r0 = pp_hash_f(r.h); r.r1 = pp_hash_f(r.h + 1u); r.r2 = pp_hash_f(r.h + 2u); r.r3 = pp_hash_f(r.h + 3u);
    r.r4 = pp_hash_f(r.h + 4u); r.r5 = pp_hash_f(r.h + 5u); r.r6 = pp_hash_f(r.h + 6u); r.r7 = pp_hash_f(r.h + 7u);
    return r;
}

// The dot's point on its entity's track at time t, world space: primitive pick, flow along it, the stray excursion.
// Shared by the stateless model (as the base position) and the stateful baselines (as the spring target).
PP_FN PPFlow pp_dot_target(PP_CREF(PPEntity) e, PP_TREF(PPDotRand) r, float t, PP_CREF(PPFrameParams) P PP_TABLES_P) {
    PPShapeDesc sd = shapes[e.shape];
    float total = 0.0f;
    for (uint i = 0; i < sd.primCount; ++i) total += prims[sd.firstPrim + i].share;
    float pick = r.r0 * total, acc = 0.0f;
    uint pi = sd.firstPrim;
    for (uint i = 0; i < sd.primCount; ++i) { acc += prims[sd.firstPrim + i].share; pi = sd.firstPrim + i; if (pick < acc) break; }

    PPFlow fl = pp_prim_flow(prims[pi], PP_VERTS_A r.r1, r.r2, r.r3, r.r4, t, P);
    float cs = cos(e.rot), sn = sin(e.rot);
    float2 w = float2(fl.pos.x * cs - fl.pos.y * sn, fl.pos.x * sn + fl.pos.y * cs) * e.scale + float2(e.x, e.y);

    // stray: now and then a dot leaves the track outward and comes straight back (probability per cycle = stray)
    if (P.stray > 0.0f) {
        float2 outv = w - float2(e.x, e.y);
        float outl = length(outv);
        float2 od0 = outl > 1e-4f ? outv / outl : float2(1.0f, 0.0f);
        float cycleLen = 1.5f + 3.0f * pp_hash_f(r.h + 16u);
        float phase = pp_hash_f(r.h + 17u);
        float cyc = floor(t / cycleLen + phase);
        float u = (t / cycleLen + phase - cyc) * cycleLen;         // seconds into this cycle
        float excursion = 0.35f;
        if (u < excursion && pp_hash_f(r.h + 18u + uint(cyc) * 7919u) < P.stray) {
            float bump = sin(u / excursion * PP_PI);
            float amp = P.strayDist * (0.25f + 0.5f * pp_hash_f(r.h + 19u)) * max(e.scale, 0.4f);
            w += od0 * bump * amp;
        }
    }
    PPFlow res; res.pos = w; res.depth = fl.depth;
    return res;
}

// Scattered start position of a dot (assembly), around its track point `w`.
PP_FN float2 pp_dot_scatter(PP_CREF(PPEntity) e, PP_TREF(PPDotRand) r, float2 w, PP_CREF(PPFrameParams) P) {
    float ang = r.r6 * PP_TWO_PI;
    float rb = pp_hash_f(r.h + 9u);
    float rad = P.scatterRadius * (0.15f + 1.35f * rb * rb) * max(e.scale, 0.4f);
    return w + float2(cos(ang), sin(ang)) * rad;
}

// Direction and speed a dot departs with when its entity dies (random, a little outward, leaning away from the killing hit).
PP_FN float2 pp_dot_burst(PP_CREF(PPEntity) e, PP_TREF(PPDotRand) r, float2 w, PP_CREF(PPFrameParams) P) {
    float ang = r.r6 * PP_TWO_PI;
    float2 dir = float2(cos(ang), sin(ang));
    float2 outv = w - float2(e.x, e.y);
    float ol = length(outv);
    float2 od = ol > 1e-4f ? outv / ol : dir;
    float bestT = -1.0f; float2 hit = float2(e.x, e.y);
    for (int i = 0; i < PP_MAX_HITS; ++i) if (e.hitT[i] > bestT) { bestT = e.hitT[i]; hit = float2(e.hitX[i], e.hitY[i]); }
    float2 away = float2(e.x, e.y) - hit;
    float al = length(away);
    float2 sb = al > 1e-4f ? away / al : float2(0.0f);
    float2 vdir = normalize(dir * 0.7f + od * 0.3f + sb * P.shotBias);
    float speed = P.burstSpeed * (0.3f + 1.2f * r.r2);
    return vdir * speed;
}

struct PPDotSample { float2 pos; float depth; float alpha; float size; float accent; float flash; };

// ---- the stateless model: everything about dot `dot` of entity `e` at time t ----
PP_FN PPDotSample pp_dot_sample(PP_CREF(PPEntity) e, uint dot, float t, PP_CREF(PPFrameParams) P PP_TABLES_P) {
    PPDotRand r = pp_dot_rand(e, dot);
    uint h = r.h;
    PPFlow tg = pp_dot_target(e, r, t, P PP_TABLES_A);
    float2 w = tg.pos;
    float alpha = 1.0f, size = 1.0f;

    // assembly: scattered start, ease onto the (moving) flow position, with a sideways swirl on the way.
    // Every dot has its own delay, its own duration (0.6..1.4x) and a skewed start radius (many near, a few far).
    if ((e.flags & PP_FLAG_NO_ASSEMBLE) == 0u) {
        float age = t - e.spawnTime;
        float delay = r.r5 * P.delaySpread;
        float dur = max(P.assembleDuration, 1e-3f) * (0.6f + 0.8f * pp_hash_f(h + 8u));
        float p = clamp((age - delay) / dur, 0.0f, 1.0f);
        if (p < 1.0f) {
            float2 start = pp_dot_scatter(e, r, w, P);
            float2 dir = start - w;
            float rad = length(dir);
            dir = rad > 1e-6f ? dir / rad : float2(1.0f, 0.0f);
            float ease = 1.0f - pow(1.0f - p, 3.0f);
            float2 perp = float2(-dir.y, dir.x) * sin(p * PP_PI) * P.swirl * rad * (r.r4 - 0.5f) * 2.0f;
            w = mix(start, w, ease) + perp;
            alpha *= smoothstep(0.0f, 0.3f, p);
            size *= 0.6f + 0.4f * p;
        }
    }

    // hits: dots near the impact are knocked along the shot's direction (mixed with their own random direction),
    // the whole body flinches along the shot and the impact area flashes; everything springs back by itself.
    float flash = 0.0f;
    for (int i = 0; i < PP_MAX_HITS; ++i) {
        float ht = e.hitT[i];
        if (ht < 0.0f) continue;
        float dt = t - ht - 0.06f * pp_hash_f(h + 20u + uint(i));   // per-dot timing jitter
        if (dt < 0.0f || dt > 1.5f) continue;
        float2 d = w - float2(e.hitX[i], e.hitY[i]);
        float dist = length(d);
        float fall = exp(-(dist * dist) / max(P.hitRadius * P.hitRadius, 1e-4f));
        float prof = dt * exp(1.0f - dt * 6.0f) * 6.0f;
        float2 dn = dist > 1e-4f ? d / dist : float2(1.0f, 0.0f);
        float2 impact = float2(cos(e.hitAngle[i]), sin(e.hitAngle[i]));
        float ra = pp_hash_f(h + 24u + uint(i)) * PP_TWO_PI;
        float2 rnd = float2(cos(ra), sin(ra));
        float2 dir = normalize(impact * P.hitDirMix + rnd * (1.0f - P.hitDirMix) + dn * 0.2f);
        float mag = (0.3f + 1.0f * pp_hash_f(h + 28u + uint(i))) * P.hitPush;
        w += dir * fall * prof * mag;
        w += impact * P.hitFlinch * max(e.scale, 0.4f) * prof * 0.3f;
        flash += fall * prof;
    }

    // death: each dot keeps flowing until its own departure time, then shoots off, slows down quickly, roams on a
    // slow wander and fades over its own lifetime. The core keeps the entity for deathSpread + deathLinger.
    if (e.deathTime >= 0.0f) {
        float a = max(t - e.deathTime, 0.0f);
        float depart = pp_hash_f(h + 10u) * P.deathSpread;
        if (a >= depart) {
            float tau = a - depart;
            float life = max(P.deathLinger, 1e-3f) * (0.4f + 0.6f * pp_hash_f(h + 11u));
            float2 v0 = pp_dot_burst(e, r, w, P);
            float k = max(P.deathDecay, 0.05f);
            w += v0 * (1.0f - exp(-k * tau)) / k;
            float wt = tau * 0.35f;
            w += float2(sin(tau * 1.3f + r.r3 * PP_TWO_PI), cos(tau * 0.9f + r.r4 * PP_TWO_PI)) * P.wander * wt;
            float fade = 1.0f - smoothstep(0.3f * life, life, tau);
            alpha *= fade;
            size *= 1.0f + 0.5f * clamp(tau / life, 0.0f, 1.0f);
            if (tau >= life) alpha = 0.0f;
        }
    }

    float dsh = 0.65f + 0.35f * (0.5f + 0.5f * tg.depth);
    PPDotSample s;
    s.pos = w; s.depth = tg.depth; s.alpha = alpha * dsh;
    s.size = size * (0.8f + 0.2f * (0.5f + 0.5f * tg.depth));
    s.accent = (P.accentOn != 0u && r.r7 < 0.012f) ? 1.0f : 0.0f;
    s.flash = flash;
    return s;
}

// ---- the stateful baselines: one integration step of dot `dot` of entity `e` (P.time, P.dt) ----
// The dot follows the same track point with a critically damped spring (P.springK, P.springD); during assembly the
// spring is tuned so the dot arrives in the same time the stateless dot takes; hits are impulses applied once; death
// switches the dot to a ballistic phase with the same burst velocity, decay, wander and fade. `gen` marks the slot's
// allocation: a mismatch means the dot is seen for the first time and is initialised (on the track if the entity is
// already assembled, scattered otherwise).
PP_FN void pp_dot_step(PP_MREF(PPDotState) s, PP_CREF(PPEntity) e, uint dot, uint gen, PP_CREF(PPFrameParams) P PP_TABLES_P) {
    float t = P.time, dt = max(P.dt, 1e-4f);
    PPDotRand r = pp_dot_rand(e, dot);
    uint h = r.h;
    PPFlow tg = pp_dot_target(e, r, t, P PP_TABLES_A);
    float age = t - e.spawnTime;
    float delay = r.r5 * P.delaySpread;
    float dur = max(P.assembleDuration, 1e-3f) * (0.6f + 0.8f * pp_hash_f(h + 8u));
    bool assembles = (e.flags & PP_FLAG_NO_ASSEMBLE) == 0u;

    if (s.gen != float(gen)) {   // first sight of this dot
        s.gen = float(gen); s.lastHit = t; s.flash = 0.0f;
        if (!assembles || age >= delay + dur) {
            PPFlow tp = pp_dot_target(e, r, t - dt, P PP_TABLES_A);
            s.x = tg.pos.x; s.y = tg.pos.y;
            s.vx = (tg.pos.x - tp.pos.x) / dt; s.vy = (tg.pos.y - tp.pos.y) / dt;
            s.phase = 1.0f;
        } else {
            float2 start = pp_dot_scatter(e, r, tg.pos, P);
            s.x = start.x; s.y = start.y; s.vx = 0.0f; s.vy = 0.0f;
            s.phase = 0.0f;
        }
    }

    float2 pos = float2(s.x, s.y), vel = float2(s.vx, s.vy);
    float alpha = 1.0f, size = 1.0f;
    bool ballistic = false;

    if (e.deathTime >= 0.0f) {
        float a = max(t - e.deathTime, 0.0f);
        float depart = pp_hash_f(h + 10u) * P.deathSpread;
        if (a >= depart) {
            ballistic = true;
            float tau = a - depart;
            float life = max(P.deathLinger, 1e-3f) * (0.4f + 0.6f * pp_hash_f(h + 11u));
            if (s.phase < 2.0f) { vel = pp_dot_burst(e, r, pos, P); s.phase = 2.0f; }   // departure impulse, once
            float k = max(P.deathDecay, 0.05f);
            vel = vel * exp(-k * dt);
            float a1 = tau * 1.3f + r.r3 * PP_TWO_PI, a2 = tau * 0.9f + r.r4 * PP_TWO_PI;
            float2 wander = (float2(sin(a1), cos(a2)) + float2(1.3f * cos(a1), -0.9f * sin(a2)) * tau) * (P.wander * 0.35f);
            pos += (vel + wander) * dt;
            float fade = 1.0f - smoothstep(0.3f * life, life, tau);
            alpha *= fade;
            size *= 1.0f + 0.5f * clamp(tau / life, 0.0f, 1.0f);
            if (tau >= life) alpha = 0.0f;
        }
    }

    if (!ballistic) {
        if (s.phase < 1.0f) {   // assembling: wait for the dot's own delay, then a spring that arrives in `dur`
            float p = clamp((age - delay) / dur, 0.0f, 1.0f);
            alpha *= smoothstep(0.0f, 0.3f, p);
            size *= 0.6f + 0.4f * p;
            if (age >= delay) {
                float w0 = 4.7f / dur;
                float2 acc = (tg.pos - pos) * (w0 * w0) - vel * (2.0f * w0);
                vel += acc * dt;
                pos += vel * dt;
            }
            if (p >= 1.0f) s.phase = 1.0f;
        } else {                // on the track: critically damped spring toward the moving track point
            float2 acc = (tg.pos - pos) * P.springK - vel * P.springD;
            vel += acc * dt;
            pos += vel * dt;
        }
        // hits: one impulse per hit on the dots near the impact, scaled so the peak displacement under the spring
        // matches the stateless push (v0 = x_peak * omega * e for a critically damped spring); the body flinches along the shot
        float w0 = sqrt(max(P.springK, 1.0f)) * 2.71828f;
        float newest = s.lastHit;
        for (int i = 0; i < PP_MAX_HITS; ++i) {
            float ht = e.hitT[i];
            if (ht <= s.lastHit || ht > t) continue;
            newest = max(newest, ht);
            float2 d = pos - float2(e.hitX[i], e.hitY[i]);
            float dist = length(d);
            float fall = exp(-(dist * dist) / max(P.hitRadius * P.hitRadius, 1e-4f));
            float2 dn = dist > 1e-4f ? d / dist : float2(1.0f, 0.0f);
            float2 impact = float2(cos(e.hitAngle[i]), sin(e.hitAngle[i]));
            float ra = pp_hash_f(h + 24u + uint(i)) * PP_TWO_PI;
            float2 rnd = float2(cos(ra), sin(ra));
            float2 dir = normalize(impact * P.hitDirMix + rnd * (1.0f - P.hitDirMix) + dn * 0.2f);
            float mag = (0.3f + 1.0f * pp_hash_f(h + 28u + uint(i))) * P.hitPush;
            vel += dir * (fall * mag * w0);
            vel += impact * (P.hitFlinch * max(e.scale, 0.4f) * 0.3f * w0);
            s.flash += fall;
        }
        s.lastHit = newest;
    }
    s.flash *= exp(-4.0f * dt);

    float dsh = 0.65f + 0.35f * (0.5f + 0.5f * tg.depth);
    s.x = pos.x; s.y = pos.y; s.vx = vel.x; s.vy = vel.y;
    s.alpha = alpha * dsh;
    s.size = size * (0.8f + 0.2f * (0.5f + 0.5f * tg.depth));
    s.accent = (P.accentOn != 0u && r.r7 < 0.012f) ? 1.0f : 0.0f;
}

PP_NS_END
#endif
