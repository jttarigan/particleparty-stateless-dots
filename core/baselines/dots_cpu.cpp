// dots_cpu.cpp — the CPU-stateful baseline. All the rules live in pp_dotmath.h (shared with the Metal compute kernel);
// this file only walks the entity ranges. Built with -O3 (project.yml) so the baseline is not handicapped.
#include "pp/pp_dots.h"
#include "pp/pp_dotmath.h"

extern "C" void pp_dots_cpu_step(const PPEntity* entities, const PPDotRange* ranges, unsigned firstEntity, unsigned endEntity,
                                 const PPDotState* prev, PPDotState* next, const PPFrameParams* params,
                                 const PPPrimitive* prims, const PPShapeDesc* shapes, const PPVertex* verts) {
    const PPFrameParams& P = *params;
    for (unsigned ei = firstEntity; ei < endEntity; ++ei) {
        const PPEntity& e = entities[ei];
        const PPDotRange r = ranges[ei];
        unsigned d0 = (e.kind == PP_KIND_PLAYER) ? 1u : 0u;   // the player's dot 0 is the orb, drawn from the record
        for (unsigned d = d0; d < r.count; ++d) {
            PPDotState s = prev[r.first + d];
            ppdot::pp_dot_step(s, e, d, r.gen, P, prims, shapes, verts);
            next[r.first + d] = s;
        }
    }
}
