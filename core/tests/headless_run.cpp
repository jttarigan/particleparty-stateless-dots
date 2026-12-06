// headless_run.cpp — pp_headless <seed> <seconds> [survival|sandbox] [scene]: per-second stats + final hash.
#include "pp/pp_core.h"
#include "../src/detmath.h"
#include <cstdio>
#include <cstdlib>
#include <cstring>

int main(int argc, char** argv) {
    unsigned long long seed = argc > 1 ? std::strtoull(argv[1], nullptr, 10) : 1;
    float seconds = argc > 2 ? std::strtof(argv[2], nullptr) : 10.0f;
    PPConfig c; pp_config_default(&c); c.seed = seed;
    c.mode = (argc > 3 && std::strcmp(argv[3], "survival") == 0) ? PP_MODE_SURVIVAL : PP_MODE_SANDBOX;
    PPWorld* w = pp_world_create(&c);
    if (argc > 4) pp_world_run_scene(w, static_cast<unsigned>(std::atoi(argv[4])));
    unsigned ticks = static_cast<unsigned>(seconds * 60.0f);
    for (unsigned t = 0; t < ticks; ++t) {
        float a = static_cast<float>(t) * 0.02f;
        PPInput in{ pp::det::cos(a), pp::det::sin(a) * 0.5f };
        pp_world_step(w, &in);
        if (t % 60 == 59) { PPStats s; pp_world_stats(w, &s); std::printf("t=%5.1f entities=%4u enemies=%3u score=%5u hp=%.2f hash=%016llx\n", s.time, s.entityCount, s.enemiesAlive, s.score, s.playerHp, pp_world_state_hash(w)); }
    }
    std::printf("final hash %016llx\n", pp_world_state_hash(w));
    pp_world_destroy(w);
    return 0;
}
