// world.h — the simulation. Tick order (fixed, documented so hashes stay meaningful):
//   1. scripted scene events for this tick
//   2. player movement
//   3. spawner (survival only)
//   4. enemies: chase, separation, contact damage
//   5. bullets: move, hit test, expire
//   6. pickups: drift, collect, expire
//   7. autofire
//   8. removal of expired entities (stable compaction), tick++
#pragma once
#include <vector>
#include <cstdint>
#include "pp/pp_core.h"
#include "rng.h"

namespace pp {

struct Entity {
    PPEntity r{};
    float vx = 0, vy = 0;
    float hp = 1, maxHp = 1, speed = 0, life = -1;   // life < 0: no expiry
    unsigned hitHead = 0;
    bool remove = false;
    // harvest
    int dots = 0, dotsInit = 0;                      // gameplay dot budget of an enemy; payload of a mote
    float absorbAcc = 0;                             // fractional dots pulled so far
    float heading = 0, headingTimer = 0;             // wander
};

struct SceneEvent { unsigned tick, op, kind, shape, tier; float x, y, scale, aux; };

class World {
public:
    explicit World(const PPConfig& c);
    void step(const PPInput& in);
    unsigned copyEntities(PPEntity* out, unsigned cap) const;
    void stats(PPStats& s) const;
    uint64_t hash() const;

    int spawn(unsigned kind, unsigned shape, unsigned tier, float x, float y, float scale);
    void hitAt(float x, float y, float radius, float damage);
    void killAt(float x, float y, float radius);
    void clear();
    int runScene(unsigned id);
    int spawnField(unsigned count, unsigned shape, unsigned tier, float scale, float jitter);
    void setMode(unsigned m) { cfg_.mode = m; }
    void setAssembly(float d, float s) { cfg_.assembleDuration = d; cfg_.delaySpread = s; }
    void setDeath(float spread, float linger) { cfg_.deathDuration = spread + linger; }
    void setHarvest(float range, float rate, float frac, float ms) { cfg_.absorbRange = range; cfg_.absorbRate = rate; cfg_.destroyFraction = frac; cfg_.moteSpeed = ms; }
    void setCombat(float knock, float life, float rate, float spd) { cfg_.hitKnock = knock; cfg_.moteLife = life; cfg_.fireRate = rate; cfg_.enemySpeedMul = spd; }

private:
    float now() const { return static_cast<float>(tick_) * cfg_.fixedDt; }
    float assembleTime() const { return cfg_.assembleDuration + cfg_.delaySpread; }
    bool solid(const Entity& e) const { return now() - e.r.spawnTime >= assembleTime(); }
    void addHit(Entity& e, float x, float y, float dx, float dy);
    void damage(Entity& e, float x, float y, float amount, float dx, float dy);
    void kill(Entity& e);
    void stepPlayer(const PPInput& in);
    void stepSpawner();
    void stepEnemies();
    void stepBullets();
    void stepPickups();
    void stepAutofire();
    void stepHarvest();
    void stepMotes();
    void stepPlayerCloud();
    void spawnMote(float x, float y, float vx, float vy, unsigned tier, int payload);
    void knockDots(Entity& e, float x, float y, float dx, float dy, int n);
    void destroyEnemy(Entity& e);
    bool gameMode() const { return cfg_.mode == PP_MODE_GAME; }
    void spawnEnemyAtEdge();

    PPConfig cfg_;
    std::vector<Entity> ents_;
    std::vector<SceneEvent> pending_;
    Rng rngSpawn_, rngWeapon_, rngSandbox_, rngSeeds_, rngEnemy_;
    unsigned tick_ = 0;
    unsigned score_ = 0, absorbed_ = 0;
    float glow_ = 0;
    float fireCooldown_ = 0, spawnCooldown_ = 1.0f, bossTimer_ = 60.0f;
    bool gameOver_ = false;
};

}
