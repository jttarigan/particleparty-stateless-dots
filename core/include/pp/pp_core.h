// pp_core.h — public C ABI of the ParticleParty simulation core.
//
// Platform-independent C++17 behind a plain-C interface, consumed from Swift (iOS/macOS), Kotlin/JNI (Android)
// and host test tools. Determinism contract: identical PPConfig + identical input sequence + the same binary give
// identical state (pp_world_state_hash). The core never reads the wall clock or unseeded randomness.
#ifndef PP_CORE_H
#define PP_CORE_H

#include "pp_types.h"

#ifdef __cplusplus
extern "C" {
#endif

#define PP_CORE_VERSION_STRING "0.1.0"

// SANDBOX: tap to spawn/hit/kill. SHOOTER: unlimited autofire survival (the first loop, kept for comparison).
// GAME: the merged loop: the player is an orb with a cloud of ammo dots; autofire spends them; hits knock dots off
// enemies as short-lived motes; the orb pulls nearby motes in (and strays off enemies it stands next to).
enum PPMode { PP_MODE_SANDBOX = 0, PP_MODE_SURVIVAL = 1, PP_MODE_GAME = 2 };

// Shape ids. 0..2 are the player's and the bullets'/pickups'; henchmen and bosses follow.
enum PPShapeId {
    PP_SHAPE_PLAYER = 0, PP_SHAPE_BULLET = 1, PP_SHAPE_PICKUP = 2,
    PP_SHAPE_H_RING = 3, PP_SHAPE_H_DISC = 4, PP_SHAPE_H_TRI = 5, PP_SHAPE_H_SQUARE = 6,
    PP_SHAPE_H_DIAMOND = 7, PP_SHAPE_H_CROSS = 8, PP_SHAPE_H_DART = 9,
    PP_SHAPE_BOSS_MANDALA = 10, PP_SHAPE_BOSS_CRAB = 11,
    PP_SHAPE_MOTE = 12,
    PP_SHAPE_COUNT = 13
};
#define PP_SHAPE_HENCHMAN_FIRST PP_SHAPE_H_RING
#define PP_SHAPE_HENCHMAN_LAST  PP_SHAPE_H_DART

typedef struct PPConfig {
    unsigned long long seed;
    float fixedDt;                 // seconds per tick (default 1/60)
    float arenaHalfW, arenaHalfH;  // world units; portrait 9 x 19.5 by default
    unsigned int mode;             // PPMode
    float deathDuration;           // seconds an entity stays after death = deathSpread + deathLinger (see pp_world_set_death)
    float dotsPerUnit;             // dots per shape unit of scale, before the renderer's own scaling
    unsigned int maxEntities;
    float assembleDuration;        // seconds a dot takes to arrive (renderer uses the same numbers)
    float delaySpread;             // seconds of random start delay; an enemy is solid after duration + spread
    // game mode
    float absorbRange;             // world units from the player's centre within which motes (and enemy strays) are pulled
    float absorbRate;              // stray dots per second pulled off a live enemy at point-blank (linear falloff)
    float destroyFraction;         // an enemy is destroyed when its dots fall to this fraction of the start
    float moteSpeed;               // top speed of a homing mote (world units per second)
    float hitKnock;                // dots knocked off an enemy per bullet hit
    float moteLife;                // seconds a free mote lives
    float fireRate;                // bullets per second (each costs one ammo dot)
    float ammoStart;               // ammo dots at the start
    float enemySpeedMul;           // multiplies every enemy's speed
} PPConfig;

typedef struct PPInput {
    float moveX, moveY;            // -1..1, already dead-zoned by the shell
} PPInput;

typedef struct PPStats {
    float time; unsigned int tick;
    unsigned int entityCount, enemiesAlive, score, wave;
    float playerHp;                // 0..1
    int gameOver;
    unsigned int absorbed, motes;  // game: dots absorbed so far, motes in flight
    unsigned int ammo;             // game: dots in the player's cloud
} PPStats;

typedef struct PPWorld PPWorld;

void      pp_config_default(PPConfig* out);
PPWorld*  pp_world_create(const PPConfig* config);
void      pp_world_destroy(PPWorld* w);
void      pp_world_step(PPWorld* w, const PPInput* input);
unsigned  pp_world_entities(const PPWorld* w, PPEntity* out, unsigned cap);  // copies up to cap records, returns the count
void      pp_world_stats(const PPWorld* w, PPStats* out);
void      pp_world_set_mode(PPWorld* w, unsigned mode);
void      pp_world_set_assembly(PPWorld* w, float duration, float delaySpread);   // keeps gameplay and look in step
void      pp_world_set_death(PPWorld* w, float spread, float linger);             // entity lifetime after death
void      pp_world_set_harvest(PPWorld* w, float range, float rate, float destroyFraction, float moteSpeed);
void      pp_world_set_combat(PPWorld* w, float hitKnock, float moteLife, float fireRate, float enemySpeedMul);
unsigned long long pp_world_state_hash(const PPWorld* w);

// Sandbox / scripting API (deterministic as long as the calls happen at the same ticks).
int       pp_world_spawn(PPWorld* w, unsigned kind, unsigned shape, unsigned tier, float x, float y, float scale);
void      pp_world_hit_at(PPWorld* w, float x, float y, float radius, float damage);
void      pp_world_kill_at(PPWorld* w, float x, float y, float radius);
void      pp_world_clear(PPWorld* w);                       // removes everything except the player
int       pp_world_run_scene(PPWorld* w, unsigned sceneId); // schedules a built-in spawn script; returns 0 if unknown
// Bench field: spawns `count` enemies of one shape on a grid that fills the arena (deterministic positions; `jitter`
// 0..1 moves each one by up to that fraction of its cell, drawn from the sandbox RNG stream). scale <= 0 picks a scale
// that fits the cell. Returns the number spawned. Used by the cost benchmarks and the legibility captures.
int       pp_world_spawn_field(PPWorld* w, unsigned count, unsigned shape, unsigned tier, float scale, float jitter);
unsigned  pp_scene_count(void);
const char* pp_scene_name(unsigned sceneId);

// Shape table (static data, the same on every platform).
const PPPrimitive* pp_shape_primitives(unsigned* count);
const PPShapeDesc* pp_shape_descs(unsigned* count);
const PPVertex*    pp_shape_vertices(unsigned* count);
const char*        pp_shape_name(unsigned shapeId);

#ifdef __cplusplus
}
#endif
#endif
