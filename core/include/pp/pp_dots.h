// pp_dots.h — the CPU-stateful baseline (paper evaluation 2, method "cpu"): a classic particle system that keeps
// position and velocity per dot and integrates them once per frame on the CPU. Render-side only: it is not part of
// the simulation state hash and it uses libm (unlike pp_core). The same rules run on the GPU in the compute baseline
// (both include pp_dotmath.h).
#ifndef PP_DOTS_H
#define PP_DOTS_H
#include "pp_types.h"
#include "pp_render.h"

#ifdef __cplusplus
extern "C" {
#endif

// Integrates the dots of entities [firstEntity, endEntity): reads each dot's state from `prev`, writes the new state to
// `next` (the two may alias). `ranges[e]` gives entity e's slots. Thread-safe for disjoint entity ranges.
void pp_dots_cpu_step(const PPEntity* entities, const PPDotRange* ranges, unsigned firstEntity, unsigned endEntity,
                      const PPDotState* prev, PPDotState* next, const PPFrameParams* params,
                      const PPPrimitive* prims, const PPShapeDesc* shapes, const PPVertex* verts);

#ifdef __cplusplus
}
#endif
#endif
