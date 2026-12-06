// pp_types.h — plain-C structs shared by the simulation core, the Swift/Kotlin shells and the GPU shaders.
// Only float and unsigned int are used so the layout is identical in C, Swift, MSL and GLSL (std430).
// Keep every struct a multiple of 16 bytes.
// GLSL (Vulkan, android/): the shader defines PP_GLSL before including; the macros below turn the C typedefs into GLSL
// structs and the enums into uint constants. In C, C++, MSL and Swift they expand to exactly the former declarations.
#ifndef PP_TYPES_H
#define PP_TYPES_H

#ifdef PP_GLSL
#define PP_U32 uint
#define PP_STRUCT(n) struct n
#define PP_STRUCT_END(n)
#else
#define PP_U32 unsigned int
#define PP_STRUCT(n) typedef struct n
#define PP_STRUCT_END(n) n
#endif

#define PP_MAX_HITS 4

#ifdef PP_GLSL   // the same values as the enums below (GLSL has no enum)
const uint PP_KIND_PLAYER = 0u;
const uint PP_KIND_ENEMY = 1u;
const uint PP_KIND_BULLET = 2u;
const uint PP_KIND_PICKUP = 3u;
const uint PP_KIND_MOTE = 4u;
const uint PP_TIER_BRONZE = 0u;
const uint PP_TIER_SILVER = 1u;
const uint PP_TIER_GOLD = 2u;
const uint PP_TIER_WHITE = 3u;
const uint PP_PRIM_CIRCLE = 0u;
const uint PP_PRIM_DISC = 1u;
const uint PP_PRIM_POLYGON = 2u;
const uint PP_PRIM_LOOP = 3u;
const uint PP_FLAG_NO_ASSEMBLE = 1u;
#else
// What an entity is, for gameplay and for colour.
enum PPKind   { PP_KIND_PLAYER = 0, PP_KIND_ENEMY = 1, PP_KIND_BULLET = 2, PP_KIND_PICKUP = 3, PP_KIND_MOTE = 4 };
// Material tier: the renderer maps it to a colour (bronze, silver, gold, white).
enum PPTier   { PP_TIER_BRONZE = 0, PP_TIER_SILVER = 1, PP_TIER_GOLD = 2, PP_TIER_WHITE = 3 };
// Primitive flow paths that make up a shape (see shapes.cpp for the table).
enum PPPrimType { PP_PRIM_CIRCLE = 0, PP_PRIM_DISC = 1, PP_PRIM_POLYGON = 2, PP_PRIM_LOOP = 3 };
// Entity flags.
enum PPEntityFlags { PP_FLAG_NO_ASSEMBLE = 1u };
#endif

// One entity as the renderer sees it. The dots are derived on the GPU from this record alone:
// (shape, seed, spawnTime, deathTime, hits) + the current time give every dot's position.
PP_STRUCT(PPEntity) {
    float x, y, rot, scale;                         // world transform (scale = shape unit in world units)
    PP_U32 shape, seed, kind, tier;                 // shape id, per-instance seed, PPKind, PPTier
    float spawnTime, deathTime, hp01, radius;       // deathTime < 0 while alive; radius = collision radius (world)
    PP_U32 dotCount, flags;
    float glow, pad1;                               // glow: extra brightness of the player's orb (absorbing)
    float hitX[PP_MAX_HITS];                        // recent hits, world space; hitT < 0 = unused
    float hitY[PP_MAX_HITS];
    float hitT[PP_MAX_HITS];
    float hitAngle[PP_MAX_HITS];                    // impact direction (radians) of each hit
} PP_STRUCT_END(PPEntity); // 128 bytes

// One primitive of a shape, in shape units (scale 1).
//   CIRCLE : centre (cx,cy), radius a, dots orbit at angular speed flow (rad/s), helix = radial helix amplitude
//   DISC   : centre (cx,cy), radius a, dots swirl inside, flow = angular speed at the rim (rad/s)
//   POLYGON: centre (cx,cy), circumradius a, b = number of sides, rot = rotation, flow = units/s along the outline
//   LOOP   : closed polyline, vertices v0 .. v0+vcount-1 of the vertex table (offset by (cx,cy), rotated by rot),
//            flow = units/s along it, helix = offset along the edge normal. Every path is closed: dots never jump.
// share = fraction of the shape's dots assigned to this primitive (normalised by the renderer).
PP_STRUCT(PPPrimitive) {
    PP_U32 type; float cx, cy, rot;
    float a, b, helix, flow;
    float share, wiggle, v0, vcount;
} PP_STRUCT_END(PPPrimitive); // 48 bytes

// One vertex of a LOOP, with the cumulative perimeter length up to it (0 at the loop's first vertex).
PP_STRUCT(PPVertex) {
    float x, y, cum, pad;
} PP_STRUCT_END(PPVertex); // 16 bytes

PP_STRUCT(PPShapeDesc) {
    PP_U32 firstPrim, primCount, pad0, pad1;
} PP_STRUCT_END(PPShapeDesc); // 16 bytes

#endif
