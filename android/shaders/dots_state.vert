#version 450
// dots_state.vert — methods cpu and compute (Dots.metal: dotVertexState). Reads the dot's PPDotState, written by the
// CPU (pp_dots_cpu_step) or by integrate.comp.
#include "common.glsl"
layout(std430, set = 0, binding = 5) readonly buffer States { PPDotState states[]; };
layout(std430, set = 0, binding = 6) readonly buffer Ranges { PPDotRange ranges[]; };
#include "dot_common.glsl"

void main() {
    uint vid = uint(gl_VertexIndex), iid = uint(gl_InstanceIndex);
    uint ei = iid / P.maxDots, dot = iid % P.maxDots;
    if (ei >= P.entityCount) { hideVertex(); return; }
    PPEntity e = entities[ei];
    PPDotRange r = ranges[ei];
    if (dot >= r.count) { hideVertex(); return; }
    if (e.kind == PP_KIND_PLAYER && dot == 0u) { orbVertex(vid, e); return; }

    PPDotState s = states[r.first + dot];
    // the trail: where the dot was trailDt ago, to first order
    dotQuad(vid, e, vec2(s.x, s.y), vec2(s.vx, s.vy) * P.trailDt, s.size, s.alpha, s.accent, s.flash);
}
