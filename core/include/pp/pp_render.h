// pp_render.h — render-side structs shared by the shells (Swift, later Kotlin), the Metal shaders and the C++
// baseline integrator. Only float and unsigned int, every struct a multiple of 16 bytes.
#ifndef PP_RENDER_H
#define PP_RENDER_H
#include "pp_types.h"

#define PP_MAX_DOTS_PER_ENTITY 1024u

// Dot rendering method (paper evaluation 2). The look is the same; where the dots live differs.
#ifdef PP_GLSL
const uint PP_METHOD_STATELESS = 0u;
const uint PP_METHOD_CPU = 1u;
const uint PP_METHOD_COMPUTE = 2u;
#else
enum PPDotMethod {
    PP_METHOD_STATELESS = 0,   // every dot is a function of (entity record, index, time), evaluated in the vertex shader
    PP_METHOD_CPU = 1,         // classic particle system: per-dot state on the CPU, integrated per frame, uploaded per frame
    PP_METHOD_COMPUTE = 2      // GPU particle system: per-dot state in a GPU buffer, a compute kernel integrates it per frame
};
#endif

PP_STRUCT(PPFrameParams) {
    float time, trailDt, dotSize, intensity;
    float scatterRadius, assembleDuration, delaySpread, swirl;
    float flowMul, deviation, helixMul, helixSpeedMul;
    float hitRadius, hitPush, burstSpeed, deathDuration;
    float viewW, viewH, ppu, trailScale;          // ppu = pixels per world unit, world origin at the view centre
    PP_U32 maxDots, entityCount, accentOn, method;
    float deathSpread, deathDecay, deathLinger, wander;   // death: per-dot departure spread (s), speed decay (1/s), roam time (s), drift
    float shotBias, hitDirMix, hitFlinch, hitFlash; // death lean; hit: along-the-shot vs random mix, body flinch, brightness flash
    float stray, strayDist, dt, springK;          // stray: probability per cycle that a dot leaves the track, how far (x scale);
                                                  // dt: seconds since the last integration (stateful methods); springK: track spring (1/s^2)
    float springD, pad5, pad6, pad7;              // springD: track spring damping (1/s)
    float colors[16];                             // 4 tiers x RGBA (bronze, silver, gold, white)
} PP_STRUCT_END(PPFrameParams);

// One dot of a stateful baseline (methods cpu and compute). 48 bytes: what a classic particle keeps.
PP_STRUCT(PPDotState) {
    float x, y, vx, vy;                 // position and velocity, world units (per second)
    float alpha, size, flash, accent;   // render attributes produced by the integrator
    float lastHit, phase, gen, pad;     // lastHit: newest hit time applied; phase 0 assembling, 1 on the track, 2 departed (dead);
                                        // gen: the allocation generation the slot was initialised for (mismatch = first sight)
} PP_STRUCT_END(PPDotState);

// Where an entity's dots live in the state pool this frame (one per entity, in entity order).
PP_STRUCT(PPDotRange) {
    PP_U32 first, count, gen, pad;
} PP_STRUCT_END(PPDotRange);

#endif
