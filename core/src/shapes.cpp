// shapes.cpp — the static shape table: every entity shape as a list of closed flow paths (shape units).
// Circles, polygon outlines and disc swirls are parametric; everything else is a LOOP (closed polyline) so a
// fixed set of dots cycles forever and never jumps. The same data is uploaded to the GPU on every platform.
#include "pp/pp_core.h"
#include "shapes.h"
#include <cmath>
#include <vector>

namespace pp {

namespace {
constexpr float kPi = 3.14159265358979323846f;

// Raw loop vertices (x, y). Loops are referenced by first index + count below.
struct V2 { float x, y; };
const V2 kLoopVerts[] = {
    // 0..1   bullet: a bar, up and back (2)
    { 0, -1 }, { 0, 1 },
    // 2..13  cross outline, arm half-width 0.3 (12)
    { 1, 0.3f }, { 0.3f, 0.3f }, { 0.3f, 1 }, { -0.3f, 1 }, { -0.3f, 0.3f }, { -1, 0.3f },
    { -1, -0.3f }, { -0.3f, -0.3f }, { -0.3f, -1 }, { 0.3f, -1 }, { 0.3f, -0.3f }, { 1, -0.3f },
    // 14..21 diamond star: centre to each of 4 tips and back (8)
    { 0, 0 }, { 1, 0 }, { 0, 0 }, { 0, 1 }, { 0, 0 }, { -1, 0 }, { 0, 0 }, { 0, -1 },
    // 22..23 dart spine: tail to nose and back (2)
    { -0.5f, 0 }, { 1, 0 },
    // 24..35 mandala star: centre to 6 tips (12)
    { 0, 0 }, { 1, 0 }, { 0, 0 }, { 0.5f, 0.866f }, { 0, 0 }, { -0.5f, 0.866f },
    { 0, 0 }, { -1, 0 }, { 0, 0 }, { -0.5f, -0.866f }, { 0, 0 }, { 0.5f, -0.866f },
    // 36..39 crab right legs: body to two tips (4)
    { 0.45f, -0.2f }, { 1.1f, -0.9f }, { 0.5f, -0.05f }, { 1.2f, -0.35f },
    // 40..43 crab left legs (4)
    { -0.45f, -0.2f }, { -1.1f, -0.9f }, { -0.5f, -0.05f }, { -1.2f, -0.35f },
};
constexpr unsigned kLoopVertCount = sizeof(kLoopVerts) / sizeof(kLoopVerts[0]);

// Loop primitive helper: type, cx, cy, rot, a, b, helix, flow, share, wiggle, v0, vcount
#define LOOP(cx, cy, helix, flow, share, v0, n) { PP_PRIM_LOOP, cx, cy, 0, 0, 0, helix, flow, share, 0, (float)(v0), (float)(n) }

const PPPrimitive kPrims[] = {
    // 0 PLAYER: the ammo cloud swirling around the orb (the orb itself is dot 0, drawn by the renderer)
    { PP_PRIM_DISC,    0, 0, 0,      1.0f,  0,    0,     2.2f,  0.7f,  0, 0, 0 },
    { PP_PRIM_CIRCLE,  0, 0, 0,      1.05f, 0,    0.10f, 1.4f,  0.3f,  0, 0, 0 },
    // 1 BULLET: a bar, dots run up and back
    LOOP(0, 0, 0.12f, 3.0f, 1.0f, 0, 2),
    // 2 PICKUP: a small helix ring
    { PP_PRIM_CIRCLE,  0, 0, 0,      1.0f,  0,    0.15f, 3.0f,  1.0f,  0, 0, 0 },
    // 3 H_RING
    { PP_PRIM_CIRCLE,  0, 0, 0,      1.0f,  0,    0.14f, 1.0f,  1.0f,  0, 0, 0 },
    // 4 H_DISC
    { PP_PRIM_DISC,    0, 0, 0,      1.0f,  0,    0,     0.8f,  0.65f, 0, 0, 0 },
    { PP_PRIM_CIRCLE,  0, 0, 0,      1.0f,  0,    0.06f, 1.4f,  0.35f, 0, 0, 0 },
    // 5 H_TRI
    { PP_PRIM_POLYGON, 0, 0, 0,      1.0f,  3,    0.10f, 1.5f,  0.7f,  0, 0, 0 },
    { PP_PRIM_DISC,    0, 0, 0,      0.35f, 0,    0,     2.0f,  0.3f,  0, 0, 0 },
    // 6 H_SQUARE
    { PP_PRIM_POLYGON, 0, 0, kPi/4,  1.0f,  4,    0.10f, 1.5f,  0.6f,  0, 0, 0 },
    { PP_PRIM_CIRCLE,  0, 0, 0,      0.5f,  0,    0.05f, -1.2f, 0.4f,  0, 0, 0 },
    // 7 H_DIAMOND: outline + a star loop through the centre
    { PP_PRIM_POLYGON, 0, 0, 0,      1.0f,  4,    0.10f, 1.5f,  0.55f, 0, 0, 0 },
    LOOP(0, 0, 0.06f, 1.8f, 0.45f, 14, 8),
    // 8 H_CROSS: one closed outline + a small core
    LOOP(0, 0, 0.08f, 2.0f, 0.78f, 2, 12),
    { PP_PRIM_DISC,    0, 0, 0,      0.28f, 0,    0,     2.0f,  0.22f, 0, 0, 0 },
    // 9 H_DART: triangle with a bright nose and a spine loop
    { PP_PRIM_POLYGON, 0, 0, 0,      1.0f,  3,    0.08f, 1.8f,  0.55f, 0, 0, 0 },
    { PP_PRIM_CIRCLE,  1.0f, 0, 0,   0.3f,  0,    0.06f, 3.0f,  0.2f,  0, 0, 0 },
    LOOP(0, 0, 0.05f, 2.5f, 0.25f, 22, 2),
    // 10 BOSS_MANDALA: ring, hexagon, triangle, core, six-spoke star loop
    { PP_PRIM_CIRCLE,  0, 0, 0,      1.0f,  0,    0.12f, 0.6f,  0.32f, 0, 0, 0 },
    { PP_PRIM_POLYGON, 0, 0, 0,      0.78f, 6,    0.08f, 1.0f,  0.27f, 0, 0, 0 },
    { PP_PRIM_POLYGON, 0, 0, 0,      0.5f,  3,    0.06f, -1.2f, 0.14f, 0, 0, 0 },
    { PP_PRIM_DISC,    0, 0, 0,      0.28f, 0,    0,     2.0f,  0.12f, 0, 0, 0 },
    LOOP(0, 0, 0.04f, 1.5f, 0.15f, 24, 12),
    // 11 BOSS_CRAB: body, claws, two leg star loops, eyes
    { PP_PRIM_DISC,    0, 0, 0,      0.6f,  0,    0,     0.8f,  0.30f, 0, 0, 0 },
    { PP_PRIM_CIRCLE,  0, 0, 0,      0.62f, 0,    0.08f, 1.0f,  0.15f, 0, 0, 0 },
    { PP_PRIM_CIRCLE,  0.9f, 0.25f, 0,  0.3f, 0,  0.10f, 2.0f,  0.10f, 0, 0, 0 },
    { PP_PRIM_CIRCLE,  -0.9f, 0.25f, 0, 0.3f, 0,  0.10f, -2.0f, 0.10f, 0, 0, 0 },
    LOOP(0, 0, 0.06f, 2.0f, 0.15f, 36, 4),
    LOOP(0, 0, 0.06f, 2.0f, 0.15f, 40, 4),
    { PP_PRIM_CIRCLE,  0.2f, 0.45f, 0,  0.08f, 0,  0.02f, 4.0f,  0.025f, 0, 0, 0 },
    { PP_PRIM_CIRCLE,  -0.2f, 0.45f, 0, 0.08f, 0,  0.02f, 4.0f,  0.025f, 0, 0, 0 },
    // 12 MOTE: a tiny swirling cluster carrying absorbed dots
    { PP_PRIM_DISC,    0, 0, 0,      1.0f,  0,    0,     4.0f,  1.0f,  0, 0, 0 },
};
constexpr unsigned kPrimCount = sizeof(kPrims) / sizeof(kPrims[0]);

const PPShapeDesc kShapes[PP_SHAPE_COUNT] = {
    { 0, 2, 0, 0 },   // PLAYER
    { 2, 1, 0, 0 },   // BULLET
    { 3, 1, 0, 0 },   // PICKUP
    { 4, 1, 0, 0 },   // H_RING
    { 5, 2, 0, 0 },   // H_DISC
    { 7, 2, 0, 0 },   // H_TRI
    { 9, 2, 0, 0 },   // H_SQUARE
    { 11, 2, 0, 0 },  // H_DIAMOND
    { 13, 2, 0, 0 },  // H_CROSS
    { 15, 3, 0, 0 },  // H_DART
    { 18, 5, 0, 0 },  // BOSS_MANDALA
    { 23, 8, 0, 0 },  // BOSS_CRAB
    { 31, 1, 0, 0 },  // MOTE
};

const ShapeInfo kInfo[PP_SHAPE_COUNT] = {
    { "player",   0.7f, 1.0f },
    { "bullet",   0.12f, 0.5f },
    { "pickup",   0.3f, 1.0f },
    { "ring",     1.0f, 1.0f },
    { "disc",     1.0f, 1.0f },
    { "tri",      1.0f, 1.0f },
    { "square",   1.0f, 1.0f },
    { "diamond",  1.0f, 1.0f },
    { "cross",    1.0f, 1.0f },
    { "dart",     1.0f, 1.0f },
    { "mandala",  2.0f, 1.1f },
    { "crab",     2.0f, 1.2f },
    { "mote",     0.2f, 1.0f },
};

// Vertex table with cumulative lengths, built once (plain float arithmetic, identical on every platform).
const std::vector<PPVertex>& vertexTable() {
    static const std::vector<PPVertex> table = [] {
        std::vector<PPVertex> out(kLoopVertCount);
        for (unsigned i = 0; i < kLoopVertCount; ++i) { out[i].x = kLoopVerts[i].x; out[i].y = kLoopVerts[i].y; out[i].cum = 0; out[i].pad = 0; }
        for (unsigned p = 0; p < kPrimCount; ++p) {
            if (kPrims[p].type != PP_PRIM_LOOP) continue;
            unsigned v0 = static_cast<unsigned>(kPrims[p].v0), n = static_cast<unsigned>(kPrims[p].vcount);
            float cum = 0;
            for (unsigned k = 0; k < n; ++k) {
                out[v0 + k].cum = cum;
                const V2& a = kLoopVerts[v0 + k];
                const V2& b = kLoopVerts[v0 + (k + 1) % n];
                cum += std::sqrt((b.x - a.x) * (b.x - a.x) + (b.y - a.y) * (b.y - a.y));
            }
        }
        return out;
    }();
    return table;
}
}

const ShapeInfo& shapeInfo(unsigned id) { return kInfo[id < PP_SHAPE_COUNT ? id : 0]; }

}

extern "C" {
const PPPrimitive* pp_shape_primitives(unsigned* count) { if (count) *count = pp::kPrimCount; return pp::kPrims; }
const PPShapeDesc* pp_shape_descs(unsigned* count) { if (count) *count = PP_SHAPE_COUNT; return pp::kShapes; }
const PPVertex* pp_shape_vertices(unsigned* count) { const auto& t = pp::vertexTable(); if (count) *count = static_cast<unsigned>(t.size()); return t.data(); }
const char* pp_shape_name(unsigned shapeId) { return pp::shapeInfo(shapeId).name; }
}
