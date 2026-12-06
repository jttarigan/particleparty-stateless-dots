#version 450
// dots.vert — method stateless (Dots.metal: dotVertex). Every dot is a pure function of (entity record, index, time),
// evaluated twice (now and trailDt ago) for the trail. Drawn as a 4-vertex triangle strip per instance.
#include "common.glsl"
#include "dot_common.glsl"

void main() {
    uint vid = uint(gl_VertexIndex), iid = uint(gl_InstanceIndex);
    uint ei = iid / P.maxDots, dot = iid % P.maxDots;   // unsigned %: defined
    if (ei >= P.entityCount) { hideVertex(); return; }
    PPEntity e = entities[ei];
    if (dot >= e.dotCount) { hideVertex(); return; }
    if (e.kind == PP_KIND_PLAYER && dot == 0u) { orbVertex(vid, e); return; }

    PPDotSample s0 = pp_dot_sample(e, dot, P.time, P);
    PPDotSample s1 = pp_dot_sample(e, dot, P.time - P.trailDt, P);
    dotQuad(vid, e, s0.pos, s0.pos - s1.pos, s0.size, s0.alpha, s0.accent, s0.flash);
}
