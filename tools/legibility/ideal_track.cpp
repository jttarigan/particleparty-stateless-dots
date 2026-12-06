// ideal_track.cpp — the ideal silhouette of every shape for evaluation 4 (legibility), from the dot model itself.
//
// Samples pp_dot_target (pp_dotmath.h, the track every method follows) with fresh uniform randoms per sample over
// several seconds of flow, entity at the origin, rotation 0, scale 1, strays off: the set of points a dot can occupy on
// the track (flow deviation and helix included). Writes one CSV per run: shape,name,x,y (shape units). The Python side
// rasterises it at the capture's pixel scale and dilates it by the dot radius.
//
//   clang++ -std=c++17 -O2 -ffp-contract=off -Icore/include core/src/*.cpp tools/legibility/ideal_track.cpp \
//       -o build/ideal_track && build/ideal_track 20000 > build/ideal_track.csv
//
// Knob defaults (deviation 0.35, helixMul 1.2, flowMul 1, helixSpeedMul 1) mirror Knobs.swift; pass name=value to
// change one (e.g. deviation=0). `stray=0.15 strayDist=0.8` (the game's values) samples the dots with their strays, for
// the paper's shape figure only; the legibility scoring keeps strays off.
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include "pp/pp_core.h"
#include "pp/pp_render.h"
#include "pp/pp_dotmath.h"

int main(int argc, char** argv) {
    unsigned perShape = argc > 1 ? static_cast<unsigned>(std::atoi(argv[1])) : 20000u;
    PPFrameParams P;
    std::memset(&P, 0, sizeof P);
    P.flowMul = 1.0f; P.deviation = 0.35f; P.helixMul = 1.2f; P.helixSpeedMul = 1.0f; P.stray = 0.0f;
    for (int i = 2; i < argc; ++i) {
        const char* eq = std::strchr(argv[i], '=');
        if (!eq) continue;
        float v = static_cast<float>(std::atof(eq + 1));
        if (!std::strncmp(argv[i], "deviation", eq - argv[i])) P.deviation = v;
        else if (!std::strncmp(argv[i], "helixMul", eq - argv[i])) P.helixMul = v;
        else if (!std::strncmp(argv[i], "flowMul", eq - argv[i])) P.flowMul = v;
        else if (!std::strncmp(argv[i], "helixSpeedMul", eq - argv[i])) P.helixSpeedMul = v;
        else if (!std::strncmp(argv[i], "stray", eq - argv[i])) P.stray = v;          // game default 0.15 (figures only)
        else if (!std::strncmp(argv[i], "strayDist", eq - argv[i])) P.strayDist = v;  // game default 0.8
        else { std::fprintf(stderr, "unknown knob %s\n", argv[i]); return 2; }
    }
    unsigned np = 0, ns = 0, nv = 0;
    const PPPrimitive* prims = pp_shape_primitives(&np);
    const PPShapeDesc* shapes = pp_shape_descs(&ns);
    const PPVertex* verts = pp_shape_vertices(&nv);
    std::printf("shape,name,x,y\n");
    for (unsigned s = PP_SHAPE_HENCHMAN_FIRST; s <= PP_SHAPE_BOSS_CRAB; ++s) {
        PPEntity e;
        std::memset(&e, 0, sizeof e);
        e.shape = s; e.scale = 1.0f;
        for (unsigned k = 0; k < perShape; ++k) {
            ppdot::PPDotRand r;
            r.h = ppdot::pp_hash_u(0xA511E9B3u + s * 0x9E3779B9u + k * 0x85EBCA6Bu);
            r.r0 = ppdot::pp_hash_f(r.h); r.r1 = ppdot::pp_hash_f(r.h + 1u); r.r2 = ppdot::pp_hash_f(r.h + 2u);
            r.r3 = ppdot::pp_hash_f(r.h + 3u); r.r4 = ppdot::pp_hash_f(r.h + 4u);
            r.r5 = r.r6 = r.r7 = 0.0f;
            float t = 8.0f * ppdot::pp_hash_f(r.h + 5u);   // anywhere in 8 s of flow
            ppdot::PPFlow f = ppdot::pp_dot_target(e, r, t, P, prims, shapes, verts);
            std::printf("%u,%s,%.5f,%.5f\n", s, pp_shape_name(s), f.pos.x, f.pos.y);
        }
    }
    return 0;
}
