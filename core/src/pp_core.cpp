#include "pp/pp_core.h"
#include "world.h"
#include <new>

namespace pp { unsigned sceneCount(); const char* sceneName(unsigned id); }

struct PPWorld { pp::World w; explicit PPWorld(const PPConfig& c) : w(c) {} };

extern "C" {

void pp_config_default(PPConfig* c) {
    if (!c) return;
    c->seed = 12345ULL; c->fixedDt = 1.0f / 60.0f;
    c->arenaHalfW = 4.5f; c->arenaHalfH = 9.75f;
    c->mode = PP_MODE_SANDBOX; c->deathDuration = 0.8f + 2.0f;
    c->dotsPerUnit = 220.0f; c->maxEntities = 1024;
    c->assembleDuration = 0.9f; c->delaySpread = 2.0f;
    c->absorbRange = 2.6f; c->absorbRate = 8.0f; c->destroyFraction = 0.3f; c->moteSpeed = 11.0f;
    c->hitKnock = 6.0f; c->moteLife = 5.0f; c->fireRate = 8.0f; c->ammoStart = 80.0f; c->enemySpeedMul = 1.0f;
}
PPWorld* pp_world_create(const PPConfig* c) {
    PPConfig cfg; if (c) cfg = *c; else pp_config_default(&cfg);
    if (cfg.maxEntities < 8) cfg.maxEntities = 8;
    return new (std::nothrow) PPWorld(cfg);
}
void pp_world_destroy(PPWorld* w) { delete w; }
void pp_world_step(PPWorld* w, const PPInput* in) { PPInput z{0, 0}; if (w) w->w.step(in ? *in : z); }
unsigned pp_world_entities(const PPWorld* w, PPEntity* out, unsigned cap) { return (w && out) ? w->w.copyEntities(out, cap) : 0; }
void pp_world_stats(const PPWorld* w, PPStats* s) { if (w && s) w->w.stats(*s); }
void pp_world_set_mode(PPWorld* w, unsigned mode) { if (w) w->w.setMode(mode); }
void pp_world_set_assembly(PPWorld* w, float d, float s) { if (w) w->w.setAssembly(d, s); }
void pp_world_set_death(PPWorld* w, float spread, float linger) { if (w) w->w.setDeath(spread, linger); }
void pp_world_set_harvest(PPWorld* w, float range, float rate, float frac, float ms) { if (w) w->w.setHarvest(range, rate, frac, ms); }
void pp_world_set_combat(PPWorld* w, float knock, float life, float rate, float spd) { if (w) w->w.setCombat(knock, life, rate, spd); }
unsigned long long pp_world_state_hash(const PPWorld* w) { return w ? w->w.hash() : 0; }
int pp_world_spawn(PPWorld* w, unsigned kind, unsigned shape, unsigned tier, float x, float y, float scale) { return w ? w->w.spawn(kind, shape, tier, x, y, scale) : -1; }
void pp_world_hit_at(PPWorld* w, float x, float y, float r, float d) { if (w) w->w.hitAt(x, y, r, d); }
void pp_world_kill_at(PPWorld* w, float x, float y, float r) { if (w) w->w.killAt(x, y, r); }
void pp_world_clear(PPWorld* w) { if (w) w->w.clear(); }
int pp_world_run_scene(PPWorld* w, unsigned id) { return w ? w->w.runScene(id) : 0; }
int pp_world_spawn_field(PPWorld* w, unsigned count, unsigned shape, unsigned tier, float scale, float jitter) { return w ? w->w.spawnField(count, shape, tier, scale, jitter) : 0; }
unsigned pp_scene_count(void) { return pp::sceneCount(); }
const char* pp_scene_name(unsigned id) { return pp::sceneName(id); }

}
