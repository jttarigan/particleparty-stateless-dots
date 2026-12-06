// determinism_test.cpp — identical runs hash identically; seeds matter; survival mode plays itself.
#include "pp/pp_core.h"
#include "../src/detmath.h"
#include <cstdio>
#include <cstdlib>

static int failures = 0;
#define CHECK(cond, msg) do { if (!(cond)) { std::printf("FAIL: %s\n", msg); failures++; } else std::printf("ok: %s\n", msg); } while (0)

static unsigned long long run(unsigned long long seed, unsigned mode, int scene, unsigned ticks, PPStats* statsOut) {
    PPConfig c; pp_config_default(&c); c.seed = seed; c.mode = mode;
    PPWorld* w = pp_world_create(&c);
    if (scene >= 0) pp_world_run_scene(w, static_cast<unsigned>(scene));
    for (unsigned t = 0; t < ticks; ++t) {
        float a = static_cast<float>(t) * 0.02f;
        PPInput in{ pp::det::cos(a), pp::det::sin(a) * 0.5f };
        pp_world_step(w, &in);
    }
    unsigned long long h = pp_world_state_hash(w);
    if (statsOut) pp_world_stats(w, statsOut);
    pp_world_destroy(w);
    return h;
}

int main() {
    PPStats s{};
    unsigned long long a = run(7, PP_MODE_SURVIVAL, -1, 1800, &s);
    unsigned long long b = run(7, PP_MODE_SURVIVAL, -1, 1800, nullptr);
    unsigned long long c = run(8, PP_MODE_SURVIVAL, -1, 1800, nullptr);
    CHECK(a == b, "same seed, same input -> same hash (survival, 30 s)");
    CHECK(a != c, "different seed -> different hash");
    CHECK(s.score > 0, "survival: the autofire scored");
    CHECK(s.entityCount > 1 && s.entityCount < 1024, "survival: entity count sane");
    std::printf("  survival 30 s: score %u, enemies alive %u, entities %u, hp %.2f, gameOver %d\n", s.score, s.enemiesAlive, s.entityCount, s.playerHp, s.gameOver);

    {   // bench field: count, placement inside the arena, determinism, equal dot counts
        PPConfig c; pp_config_default(&c); c.seed = 3;
        PPWorld* w1 = pp_world_create(&c); PPWorld* w2 = pp_world_create(&c);
        int n1 = pp_world_spawn_field(w1, 100, PP_SHAPE_H_RING, PP_TIER_BRONZE, 0.0f, 0.3f);
        int n2 = pp_world_spawn_field(w2, 100, PP_SHAPE_H_RING, PP_TIER_BRONZE, 0.0f, 0.3f);
        CHECK(n1 == 100 && n2 == 100, "field: 100 enemies spawned");
        static PPEntity ents[1024];
        unsigned n = pp_world_entities(w1, ents, 1024);
        bool inside = true, sameDots = true;
        for (unsigned i = 1; i < n; ++i) {
            if (ents[i].x < -c.arenaHalfW || ents[i].x > c.arenaHalfW || ents[i].y < -c.arenaHalfH || ents[i].y > c.arenaHalfH) inside = false;
            if (ents[i].dotCount != ents[1].dotCount) sameDots = false;
        }
        CHECK(n == 101 && inside && sameDots, "field: all inside the arena with equal dot counts");
        for (int t = 0; t < 300; ++t) { pp_world_step(w1, nullptr); pp_world_step(w2, nullptr); }
        CHECK(pp_world_state_hash(w1) == pp_world_state_hash(w2), "field: identical after 300 ticks");
        pp_world_destroy(w1); pp_world_destroy(w2);
    }

    PPStats hv{};
    unsigned long long h1 = run(7, PP_MODE_GAME, -1, 3600, &hv);
    unsigned long long h2 = run(7, PP_MODE_GAME, -1, 3600, nullptr);
    CHECK(h1 == h2, "game mode replays identically (60 s)");
    CHECK(hv.absorbed > 0, "game: the player absorbed dots");
    CHECK(hv.score > 0, "game: an enemy was destroyed");
    std::printf("  game 60 s: absorbed %u, ammo %u, score %u, enemies alive %u, motes %u, entities %u, hp %.2f, gameOver %d\n",
                hv.absorbed, hv.ammo, hv.score, hv.enemiesAlive, hv.motes, hv.entityCount, hv.playerHp, hv.gameOver);

    PPStats g{};
    unsigned long long d = run(1, PP_MODE_SANDBOX, 0, 600, &g);
    unsigned long long e = run(1, PP_MODE_SANDBOX, 0, 600, nullptr);
    CHECK(d == e, "scene grid replays identically");
    CHECK(g.entityCount >= 7, "scene grid spawned its seven henchmen");
    std::printf("  scene grid @600: hash %016llx, entities %u, enemies alive %u\n", d, g.entityCount, g.enemiesAlive);
    PPStats bs{};
    unsigned long long f = run(1, PP_MODE_SANDBOX, 1, 300, &bs);
    std::printf("  scene boss @300: hash %016llx, entities %u\n", f, bs.entityCount);
    unsigned long long sw = run(1, PP_MODE_SANDBOX, 2, 600, &bs);
    std::printf("  scene swarm @600: hash %016llx, entities %u\n", sw, bs.entityCount);
    CHECK(bs.entityCount == 25, "scene swarm spawned 24 henchmen + player");

    unsigned nPrim = 0, nShape = 0;
    pp_shape_primitives(&nPrim); const PPShapeDesc* sd = pp_shape_descs(&nShape);
    bool ok = nShape == PP_SHAPE_COUNT;
    for (unsigned i = 0; i < nShape && ok; ++i) ok = sd[i].firstPrim + sd[i].primCount <= nPrim;
    CHECK(ok, "shape table indices are within the primitive table");
    CHECK(sizeof(PPEntity) == 128 && sizeof(PPPrimitive) == 48 && sizeof(PPShapeDesc) == 16 && sizeof(PPVertex) == 16, "GPU struct sizes");
    unsigned nVert = 0; const PPVertex* vt = pp_shape_vertices(&nVert); const PPPrimitive* pr = pp_shape_primitives(&nPrim);
    bool loopsOk = true;
    for (unsigned i = 0; i < nPrim; ++i) {
        if (pr[i].type != PP_PRIM_LOOP) continue;
        unsigned v0 = (unsigned)pr[i].v0, n = (unsigned)pr[i].vcount;
        if (n < 2 || v0 + n > nVert) { loopsOk = false; continue; }
        for (unsigned k = 1; k < n; ++k) if (!(vt[v0 + k].cum > vt[v0 + k - 1].cum)) loopsOk = false;
    }
    CHECK(loopsOk, "every LOOP primitive has >= 2 vertices in range with increasing cumulative length");

    std::printf(failures ? "%d FAILURE(S)\n" : "all passed\n", failures);
    return failures ? 1 : 0;
}
