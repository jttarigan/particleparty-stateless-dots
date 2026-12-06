#include "world.h"
#include "shapes.h"
#include "detmath.h"
#include <algorithm>
#include <cmath>
#include <cstring>

namespace pp {

namespace {
float clampf(float v, float lo, float hi) { return v < lo ? lo : (v > hi ? hi : v); }

// Deterministic atan2 (Cephes atanf polynomial + quadrant fix-up), only used for bullet orientation.
float detAtan(float x) {
    float y = 0.0f; float sign = 1.0f;
    if (x < 0) { x = -x; sign = -1.0f; }
    if (x > 2.414213562373095f) { y = det::kPi * 0.5f; x = -1.0f / x; }
    else if (x > 0.4142135623730950f) { y = det::kPi * 0.25f; x = (x - 1.0f) / (x + 1.0f); }
    float z = x * x;
    y += (((8.05374449538e-2f * z - 1.38776856032e-1f) * z + 1.99777106478e-1f) * z - 3.33329491539e-1f) * z * x + x;
    return sign * y;
}
float detAtan2(float y, float x) {
    if (x == 0.0f) { if (y > 0.0f) return det::kPi * 0.5f; if (y < 0.0f) return -det::kPi * 0.5f; return 0.0f; }
    float a = detAtan(y / x);
    if (x < 0.0f) a += (y >= 0.0f) ? det::kPi : -det::kPi;
    return a;
}

// Built-in sandbox scenes (op: 0 spawn, 1 hit at (x,y) radius scale damage aux, 2 kill at (x,y) radius scale).
const SceneEvent kSceneGrid[] = {
    { 0,   0, PP_KIND_ENEMY, PP_SHAPE_H_RING,    PP_TIER_BRONZE, -2.2f,  5.0f, 0.8f, 0 },
    { 20,  0, PP_KIND_ENEMY, PP_SHAPE_H_DISC,    PP_TIER_SILVER,  2.2f,  5.0f, 0.8f, 0 },
    { 40,  0, PP_KIND_ENEMY, PP_SHAPE_H_TRI,     PP_TIER_BRONZE, -2.2f,  1.5f, 0.8f, 0 },
    { 60,  0, PP_KIND_ENEMY, PP_SHAPE_H_SQUARE,  PP_TIER_SILVER,  2.2f,  1.5f, 0.8f, 0 },
    { 80,  0, PP_KIND_ENEMY, PP_SHAPE_H_DIAMOND, PP_TIER_BRONZE, -2.2f, -2.0f, 0.8f, 0 },
    { 100, 0, PP_KIND_ENEMY, PP_SHAPE_H_CROSS,   PP_TIER_SILVER,  2.2f, -2.0f, 0.8f, 0 },
    { 120, 0, PP_KIND_ENEMY, PP_SHAPE_H_DART,    PP_TIER_BRONZE,  0.0f, -5.5f, 0.8f, 0 },
    { 240, 1, 0, 0, 0, -1.6f, 5.0f, 0.6f, 1.0f },
    { 300, 2, 0, 0, 0,  2.2f, 5.0f, 0.6f, 0 },
};
const SceneEvent kSceneBoss[] = {
    { 0,  0, PP_KIND_ENEMY, PP_SHAPE_BOSS_MANDALA, PP_TIER_GOLD, 0.0f,  3.5f, 2.2f, 0 },
    { 90, 0, PP_KIND_ENEMY, PP_SHAPE_BOSS_CRAB,    PP_TIER_GOLD, 0.0f, -4.5f, 2.0f, 0 },
};
struct SceneDef { const char* name; const SceneEvent* ev; unsigned n; };
const SceneDef kScenes[] = {
    { "grid",  kSceneGrid, sizeof(kSceneGrid) / sizeof(kSceneGrid[0]) },
    { "boss",  kSceneBoss, sizeof(kSceneBoss) / sizeof(kSceneBoss[0]) },
    { "swarm", nullptr, 0 },   // generated procedurally in runScene
};
}

World::World(const PPConfig& c) : cfg_(c) {
    rngSpawn_.seedWith(c.seed, RNG_STREAM_SPAWN);
    rngWeapon_.seedWith(c.seed, RNG_STREAM_WEAPON);
    rngSandbox_.seedWith(c.seed, RNG_STREAM_SANDBOX);
    rngSeeds_.seedWith(c.seed, RNG_STREAM_SEEDS);
    rngEnemy_.seedWith(c.seed, RNG_STREAM_ENEMY);
    ents_.reserve(c.maxEntities);
    spawn(PP_KIND_PLAYER, PP_SHAPE_PLAYER, PP_TIER_WHITE, 0.0f, 0.0f, 0.45f);
    ents_[0].r.flags |= PP_FLAG_NO_ASSEMBLE;
    ents_[0].hp = ents_[0].maxHp = 1.0f;
    ents_[0].dots = static_cast<int>(c.ammoStart);
    stepPlayerCloud();
}

int World::spawn(unsigned kind, unsigned shape, unsigned tier, float x, float y, float scale) {
    if (ents_.size() >= cfg_.maxEntities || shape >= PP_SHAPE_COUNT) return -1;
    const ShapeInfo& info = shapeInfo(shape);
    Entity e;
    e.r.x = x; e.r.y = y; e.r.rot = 0; e.r.scale = scale;
    e.r.shape = shape; e.r.seed = rngSeeds_.next(); e.r.kind = kind; e.r.tier = tier;
    e.r.spawnTime = now(); e.r.deathTime = -1.0f; e.r.hp01 = 1.0f;
    e.r.radius = info.extent * scale;
    float dots = cfg_.dotsPerUnit * info.dotWeight * scale;
    e.r.dotCount = static_cast<unsigned>(dots < 4.0f ? 4.0f : dots);
    e.r.glow = 0.0f;
    for (int i = 0; i < PP_MAX_HITS; ++i) { e.r.hitX[i] = e.r.hitY[i] = 0; e.r.hitT[i] = -1.0f; e.r.hitAngle[i] = 0; }
    e.dots = e.dotsInit = static_cast<int>(e.r.dotCount);
    if (kind == PP_KIND_ENEMY) {
        e.heading = rngEnemy_.range(0.0f, det::kTwoPi); e.headingTimer = rngEnemy_.range(0.3f, 1.5f);
        float hp = tier == PP_TIER_BRONZE ? 3.0f : (tier == PP_TIER_SILVER ? 8.0f : 60.0f);
        if (shape >= PP_SHAPE_BOSS_MANDALA) hp = 80.0f;
        e.hp = e.maxHp = hp;
        e.speed = (tier == PP_TIER_BRONZE ? 1.1f : (tier == PP_TIER_SILVER ? 0.9f : 0.5f)) * cfg_.enemySpeedMul;
    } else if (kind == PP_KIND_PICKUP) {
        e.life = 12.0f;
    }
    ents_.push_back(e);
    return static_cast<int>(ents_.size() - 1);
}

void World::addHit(Entity& e, float x, float y, float dx, float dy) {
    unsigned i = e.hitHead % PP_MAX_HITS; e.hitHead++;
    e.r.hitX[i] = x; e.r.hitY[i] = y; e.r.hitT[i] = now();
    e.r.hitAngle[i] = (dx == 0.0f && dy == 0.0f) ? 0.0f : detAtan2(dy, dx);
}

void World::damage(Entity& e, float x, float y, float amount, float dx, float dy) {
    if (e.r.deathTime >= 0.0f) return;
    addHit(e, x, y, dx, dy);
    e.hp -= amount;
    e.r.hp01 = clampf(e.hp / e.maxHp, 0.0f, 1.0f);
    if (e.hp <= 0.0f) kill(e);
}

void World::kill(Entity& e) {
    if (e.r.deathTime >= 0.0f) return;
    e.r.deathTime = now();
    e.r.hp01 = 0.0f;
    if (e.r.kind == PP_KIND_ENEMY) {
        score_ += e.r.tier == PP_TIER_BRONZE ? 10 : (e.r.tier == PP_TIER_SILVER ? 30 : 200);
        // The pickup is spawned after the loop that iterates entities, via the pending list, to keep iteration safe.
        pending_.push_back({ tick_ + 1, 0, PP_KIND_PICKUP, PP_SHAPE_PICKUP, e.r.tier, e.r.x, e.r.y, 0.22f, 0 });
    }
}

void World::hitAt(float x, float y, float radius, float dmg) {
    for (size_t i = 1; i < ents_.size(); ++i) {
        Entity& e = ents_[i];
        if (e.r.kind != PP_KIND_ENEMY) continue;
        float d = det::length(e.r.x - x, e.r.y - y);
        if (d <= radius + e.r.radius) damage(e, x, y, dmg, e.r.x - x, e.r.y - y);   // sandbox: push from the tap toward the centre
    }
}

void World::killAt(float x, float y, float radius) {
    for (size_t i = 1; i < ents_.size(); ++i) {
        Entity& e = ents_[i];
        if (e.r.kind != PP_KIND_ENEMY) continue;
        float d = det::length(e.r.x - x, e.r.y - y);
        if (d <= radius + e.r.radius) kill(e);
    }
}

void World::clear() {
    if (ents_.size() > 1) ents_.erase(ents_.begin() + 1, ents_.end());
    pending_.clear();
}

int World::runScene(unsigned id) {
    const unsigned n = sizeof(kScenes) / sizeof(kScenes[0]);
    if (id >= n) return 0;
    const SceneDef& s = kScenes[id];
    if (s.ev) {
        for (unsigned i = 0; i < s.n; ++i) { SceneEvent e = s.ev[i]; e.tick += tick_; pending_.push_back(e); }
    } else {
        // swarm: 24 henchmen on a ring, 10 ticks apart
        for (unsigned i = 0; i < 24; ++i) {
            float a = static_cast<float>(i) * (det::kTwoPi / 24.0f);
            float r = 3.0f + 2.5f * static_cast<float>(i % 3);
            SceneEvent e{ tick_ + i * 10, 0, PP_KIND_ENEMY, PP_SHAPE_HENCHMAN_FIRST + (i % 7), i % 4 == 0 ? PP_TIER_SILVER : PP_TIER_BRONZE,
                          r * det::cos(a), r * det::sin(a) * 1.6f, 0.7f, 0 };
            pending_.push_back(e);
        }
    }
    return 1;
}

int World::spawnField(unsigned count, unsigned shape, unsigned tier, float scale, float jitter) {
    if (count == 0 || shape >= PP_SHAPE_COUNT) return 0;
    const float W = cfg_.arenaHalfW * 2.0f, H = cfg_.arenaHalfH * 2.0f;
    // columns ~ sqrt(count * W/H) so cells are close to square
    unsigned cols = static_cast<unsigned>(std::sqrt(static_cast<float>(count) * W / H) + 0.5f);
    if (cols < 1) cols = 1;
    unsigned rows = (count + cols - 1) / cols;
    const float cw = W / static_cast<float>(cols), ch = H / static_cast<float>(rows);
    const float cell = cw < ch ? cw : ch;
    const ShapeInfo& info = shapeInfo(shape);
    if (scale <= 0.0f) scale = 0.4f * cell / info.extent;
    jitter = clampf(jitter, 0.0f, 1.0f);
    int spawned = 0;
    for (unsigned i = 0; i < count; ++i) {
        unsigned c = i % cols, r = i / cols;
        float x = -cfg_.arenaHalfW + cw * (static_cast<float>(c) + 0.5f);
        float y =  cfg_.arenaHalfH - ch * (static_cast<float>(r) + 0.5f);
        if (jitter > 0.0f) { x += rngSandbox_.range(-0.5f, 0.5f) * cw * jitter; y += rngSandbox_.range(-0.5f, 0.5f) * ch * jitter; }
        if (spawn(PP_KIND_ENEMY, shape, tier, x, y, scale) < 0) break;
        ++spawned;
    }
    return spawned;
}

void World::stepPlayer(const PPInput& in) {
    Entity& p = ents_[0];
    float mx = clampf(in.moveX, -1.0f, 1.0f), my = clampf(in.moveY, -1.0f, 1.0f);
    float len = det::length(mx, my);
    if (len > 1.0f) { mx /= len; my /= len; }
    const float speed = 5.5f;
    p.vx = mx * speed; p.vy = my * speed;
    p.r.x = clampf(p.r.x + p.vx * cfg_.fixedDt, -cfg_.arenaHalfW + p.r.radius, cfg_.arenaHalfW - p.r.radius);
    p.r.y = clampf(p.r.y + p.vy * cfg_.fixedDt, -cfg_.arenaHalfH + p.r.radius, cfg_.arenaHalfH - p.r.radius);
    if (len > 0.001f) p.r.rot = detAtan2(my, mx) - det::kPi * 0.5f;
}

void World::spawnEnemyAtEdge() {
    float t = now();
    unsigned edge = rngSpawn_.below(4);
    float u = rngSpawn_.unit();
    float x, y; const float m = 1.0f;
    switch (edge) {
        case 0: x = -cfg_.arenaHalfW + u * 2.0f * cfg_.arenaHalfW; y = cfg_.arenaHalfH + m; break;
        case 1: x = -cfg_.arenaHalfW + u * 2.0f * cfg_.arenaHalfW; y = -cfg_.arenaHalfH - m; break;
        case 2: x = -cfg_.arenaHalfW - m; y = -cfg_.arenaHalfH + u * 2.0f * cfg_.arenaHalfH; break;
        default: x = cfg_.arenaHalfW + m; y = -cfg_.arenaHalfH + u * 2.0f * cfg_.arenaHalfH; break;
    }
    unsigned shape = PP_SHAPE_HENCHMAN_FIRST + rngSpawn_.below(PP_SHAPE_HENCHMAN_LAST - PP_SHAPE_HENCHMAN_FIRST + 1);
    float silverP = t / 180.0f; if (silverP > 0.35f) silverP = 0.35f;
    unsigned tier = rngSpawn_.unit() < silverP ? PP_TIER_SILVER : PP_TIER_BRONZE;
    float scale = tier == PP_TIER_SILVER ? rngSpawn_.range(0.75f, 0.9f) : rngSpawn_.range(0.6f, 0.75f);
    int i = spawn(PP_KIND_ENEMY, shape, tier, x, y, scale);
    if (i >= 0) ents_[i].speed *= rngSpawn_.range(0.85f, 1.15f);
}

void World::stepSpawner() {
    if (cfg_.mode == PP_MODE_SANDBOX || gameOver_) return;
    float t = now();
    spawnCooldown_ -= cfg_.fixedDt;
    if (spawnCooldown_ <= 0.0f) {
        spawnEnemyAtEdge();
        float interval = 1.4f - t / 120.0f; if (interval < 0.35f) interval = 0.35f;
        spawnCooldown_ += interval;
    }
    bossTimer_ -= cfg_.fixedDt;
    if (bossTimer_ <= 0.0f) {
        bossTimer_ = 75.0f;
        unsigned shape = rngSpawn_.below(2) == 0 ? PP_SHAPE_BOSS_MANDALA : PP_SHAPE_BOSS_CRAB;
        float side = rngSpawn_.below(2) == 0 ? -1.0f : 1.0f;
        spawn(PP_KIND_ENEMY, shape, PP_TIER_GOLD, 0.0f, side * (cfg_.arenaHalfH + 2.5f), 2.1f);
    }
}

void World::stepEnemies() {
    Entity& p = ents_[0];
    const float dt = cfg_.fixedDt, t = now();
    const bool chase = cfg_.mode == PP_MODE_SURVIVAL && !gameOver_;
    const bool wander = cfg_.mode == PP_MODE_GAME && !gameOver_;
    const size_t n = ents_.size();
    for (size_t i = 1; i < n; ++i) {
        Entity& e = ents_[i];
        if (e.r.kind != PP_KIND_ENEMY) continue;
        if (e.r.deathTime >= 0.0f) { if (t - e.r.deathTime > cfg_.deathDuration) e.remove = true; continue; }
        float assembled = clampf((t - e.r.spawnTime) / assembleTime(), 0.0f, 1.0f);   // moves in gently while assembling
        if (chase) {
            float dx = p.r.x - e.r.x, dy = p.r.y - e.r.y;
            float d = det::length(dx, dy);
            if (d > 0.001f) { dx /= d; dy /= d; }
            float sx = 0, sy = 0;   // separation from other enemies
            for (size_t j = 1; j < n; ++j) {
                if (j == i) continue;
                const Entity& o = ents_[j];
                if (o.r.kind != PP_KIND_ENEMY || o.r.deathTime >= 0.0f) continue;
                float ox = e.r.x - o.r.x, oy = e.r.y - o.r.y;
                float od = det::length(ox, oy), minD = e.r.radius + o.r.radius;
                if (od < minD && od > 0.001f) { float k = (minD - od) / minD; sx += ox / od * k; sy += oy / od * k; }
            }
            float v = e.speed * (0.3f + 0.7f * assembled);
            e.vx = dx * v + sx * 2.0f; e.vy = dy * v + sy * 2.0f;
            e.r.x += e.vx * dt; e.r.y += e.vy * dt;
            e.r.rot = detAtan2(dy, dx) - det::kPi * 0.5f;
            float pd = det::length(p.r.x - e.r.x, p.r.y - e.r.y);
            if (pd < e.r.radius + p.r.radius && assembled >= 1.0f) {
                p.hp -= 0.25f * dt; p.r.hp01 = clampf(p.hp, 0.0f, 1.0f);
                if (p.hp <= 0.0f) gameOver_ = true;
            }
        } else if (wander) {
            // random wander with a mild pull toward the player; steer back when leaving the arena
            e.headingTimer -= dt;
            if (e.headingTimer <= 0.0f) {
                float toP = detAtan2(p.r.y - e.r.y, p.r.x - e.r.x);
                e.heading = toP + rngEnemy_.range(-1.3f, 1.3f);
                e.headingTimer = rngEnemy_.range(0.6f, 2.0f);
            }
            float tx = det::cos(e.heading), ty = det::sin(e.heading);
            if (e.r.x > cfg_.arenaHalfW - 0.5f) tx = -1.0f; else if (e.r.x < -cfg_.arenaHalfW + 0.5f) tx = 1.0f;
            if (e.r.y > cfg_.arenaHalfH - 0.5f) ty = -1.0f; else if (e.r.y < -cfg_.arenaHalfH + 0.5f) ty = 1.0f;
            float tl = det::length(tx, ty); if (tl > 0.001f) { tx /= tl; ty /= tl; }
            float v = e.speed * (0.3f + 0.7f * assembled);
            // smooth turning
            e.vx += (tx * v - e.vx) * 2.5f * dt; e.vy += (ty * v - e.vy) * 2.5f * dt;
            e.r.x += e.vx * dt; e.r.y += e.vy * dt;
            float sl = det::length(e.vx, e.vy);
            if (sl > 0.05f) e.r.rot = detAtan2(e.vy, e.vx) - det::kPi * 0.5f;
            float pd = det::length(p.r.x - e.r.x, p.r.y - e.r.y);
            if (pd < e.r.radius + p.r.radius && assembled >= 1.0f) {
                p.hp -= 0.25f * dt; p.r.hp01 = clampf(p.hp, 0.0f, 1.0f);
                if (p.hp <= 0.0f) gameOver_ = true;
            }
        }
    }
}

void World::stepBullets() {
    const float dt = cfg_.fixedDt;
    const size_t n = ents_.size();
    for (size_t i = 1; i < n; ++i) {
        Entity& b = ents_[i];
        if (b.r.kind != PP_KIND_BULLET) continue;
        b.r.x += b.vx * dt; b.r.y += b.vy * dt;
        b.life -= dt;
        if (b.life <= 0.0f) { b.remove = true; continue; }
        for (size_t j = 1; j < n; ++j) {
            Entity& e = ents_[j];
            if (e.r.kind != PP_KIND_ENEMY || e.r.deathTime >= 0.0f) continue;
            if (solid(e) && det::length(e.r.x - b.r.x, e.r.y - b.r.y) < e.r.radius) {
                if (gameMode()) {
                    addHit(e, b.r.x, b.r.y, b.vx, b.vy);
                    knockDots(e, b.r.x, b.r.y, b.vx, b.vy, static_cast<int>(cfg_.hitKnock));
                } else {
                    damage(e, b.r.x, b.r.y, 1.0f, b.vx, b.vy);
                }
                b.remove = true;
                break;
            }
        }
    }
}

void World::stepPickups() {
    Entity& p = ents_[0];
    const float dt = cfg_.fixedDt;
    for (size_t i = 1; i < ents_.size(); ++i) {
        Entity& k = ents_[i];
        if (k.r.kind != PP_KIND_PICKUP) continue;
        k.life -= dt;
        if (k.life <= 0.0f) { k.remove = true; continue; }
        float dx = p.r.x - k.r.x, dy = p.r.y - k.r.y, d = det::length(dx, dy);
        if (d < 2.5f && d > 0.001f) { float v = 6.0f; k.r.x += dx / d * v * dt; k.r.y += dy / d * v * dt; }
        if (d < 0.45f) { score_ += 1; k.remove = true; }
    }
}

void World::stepAutofire() {
    if (cfg_.mode == PP_MODE_SANDBOX || gameOver_) return;
    const float dt = cfg_.fixedDt;
    fireCooldown_ -= dt;
    if (fireCooldown_ > 0.0f) return;
    Entity& p = ents_[0];
    if (gameMode() && p.dots <= 0) { fireCooldown_ = 0.0f; return; }
    int best = -1; float bestD = 9.0f;
    for (size_t i = 1; i < ents_.size(); ++i) {
        const Entity& e = ents_[i];
        if (e.r.kind != PP_KIND_ENEMY || e.r.deathTime >= 0.0f || !solid(e)) continue;
        float d = det::length(e.r.x - p.r.x, e.r.y - p.r.y);
        if (d < bestD) { bestD = d; best = static_cast<int>(i); }
    }
    if (best < 0) return;
    const Entity& e = ents_[best];
    float dx = e.r.x - p.r.x, dy = e.r.y - p.r.y, d = det::length(dx, dy);
    if (d < 0.001f) return;
    dx /= d; dy /= d;
    float spread = rngWeapon_.range(-0.04f, 0.04f);
    float ca = det::cos(spread), sa = det::sin(spread);
    float fx = dx * ca - dy * sa, fy = dx * sa + dy * ca;
    int i = spawn(PP_KIND_BULLET, PP_SHAPE_BULLET, PP_TIER_WHITE, p.r.x + fx * p.r.radius * 1.1f, p.r.y + fy * p.r.radius * 1.1f, 0.16f);
    if (i >= 0) {
        Entity& b = ents_[i];
        const float speed = 14.0f;
        b.vx = fx * speed; b.vy = fy * speed; b.life = 0.9f;
        b.r.rot = detAtan2(fy, fx) - det::kPi * 0.5f;
        b.r.flags |= PP_FLAG_NO_ASSEMBLE;
        b.r.dotCount = 3;
        if (gameMode()) ents_[0].dots -= 1;
    }
    fireCooldown_ += 1.0f / (cfg_.fireRate > 0.5f ? cfg_.fireRate : 0.5f);
}

void World::spawnMote(float x, float y, float vx, float vy, unsigned tier, int payload) {
    int i = spawn(PP_KIND_MOTE, PP_SHAPE_MOTE, tier, x, y, 0.16f);
    if (i < 0) return;
    Entity& m = ents_[i];
    m.vx = vx; m.vy = vy; m.dots = payload;
    m.life = m.maxHp = cfg_.moteLife * rngEnemy_.range(0.7f, 1.2f);
    m.r.dotCount = static_cast<unsigned>(payload < 2 ? 2 : (payload > 12 ? 12 : payload));
    m.r.flags |= PP_FLAG_NO_ASSEMBLE;
}

// Knock n dots off an enemy at (x,y) along (dx,dy): they leave as motes of 2 dots with a spread; destroy if too few.
void World::knockDots(Entity& e, float x, float y, float dx, float dy, int n) {
    if (e.r.deathTime >= 0.0f || e.remove) return;
    float dl = det::length(dx, dy);
    float ux = dl > 0.001f ? dx / dl : 1.0f, uy = dl > 0.001f ? dy / dl : 0.0f;
    int left = n < e.dots ? n : e.dots;
    e.dots -= left;
    while (left > 0) {
        int payload = left >= 2 ? 2 : left; left -= payload;
        float a = rngEnemy_.range(-0.9f, 0.9f);
        float ca = det::cos(a), sa = det::sin(a);
        float vx = (ux * ca - uy * sa), vy = (ux * sa + uy * ca);
        float sp = rngEnemy_.range(2.5f, 5.0f);
        spawnMote(x + vx * 0.1f, y + vy * 0.1f, vx * sp, vy * sp, e.r.tier, payload);
    }
    e.r.dotCount = static_cast<unsigned>(e.dots < 2 ? 2 : e.dots);
    e.r.hp01 = e.dotsInit > 0 ? clampf(static_cast<float>(e.dots) / static_cast<float>(e.dotsInit), 0.0f, 1.0f) : 0.0f;
    if (e.dots <= static_cast<int>(cfg_.destroyFraction * static_cast<float>(e.dotsInit))) destroyEnemy(e);
}

// Destroyed: the rest blasts off everywhere as 5-dot motes that live for moteLife and can be collected.
void World::destroyEnemy(Entity& e) {
    score_ += e.r.tier == PP_TIER_BRONZE ? 10 : (e.r.tier == PP_TIER_SILVER ? 30 : 200);
    int left = e.dots;
    while (left > 0) {
        int payload = left >= 5 ? 5 : left; left -= payload;
        float a = rngEnemy_.range(0.0f, det::kTwoPi);
        float sp = rngEnemy_.range(4.0f, 9.0f);
        float rx = e.r.x + det::cos(a) * e.r.radius * rngEnemy_.range(0.2f, 1.0f);
        float ry = e.r.y + det::sin(a) * e.r.radius * rngEnemy_.range(0.2f, 1.0f);
        spawnMote(rx, ry, det::cos(a) * sp, det::sin(a) * sp, e.r.tier, payload);
    }
    e.dots = 0;
    e.remove = true;   // the motes are the death animation
}

// Standing next to a live enemy (outside its body) pulls stray dots off it, slowly.
void World::stepHarvest() {
    if (!gameMode() || gameOver_) return;
    Entity& p = ents_[0];
    const float dt = cfg_.fixedDt;
    const size_t n = ents_.size();
    for (size_t i = 1; i < n; ++i) {
        Entity& e = ents_[i];
        if (e.r.kind != PP_KIND_ENEMY || e.r.deathTime >= 0.0f || !solid(e)) continue;
        float dx = p.r.x - e.r.x, dy = p.r.y - e.r.y, d = det::length(dx, dy);
        float inner = e.r.radius + p.r.radius;
        float range = cfg_.absorbRange + e.r.radius;
        if (d <= inner || d >= range) continue;
        float k = 1.0f - (d - inner) / (range - inner);
        e.absorbAcc += cfg_.absorbRate * k * dt;
        while (e.absorbAcc >= 1.0f && e.dots > 0) {
            e.absorbAcc -= 1.0f;
            e.dots -= 1;
            // release from the enemy's edge facing the player, with a sideways kick
            float ux = dx / d, uy = dy / d;
            float side = rngEnemy_.range(-1.0f, 1.0f);
            float ox = e.r.x + ux * e.r.radius * rngEnemy_.range(0.6f, 1.1f) - uy * side * e.r.radius * 0.6f;
            float oy = e.r.y + uy * e.r.radius * rngEnemy_.range(0.6f, 1.1f) + ux * side * e.r.radius * 0.6f;
            spawnMote(ox, oy, -uy * side * 2.0f + ux * 1.0f, ux * side * 2.0f + uy * 1.0f, e.r.tier, 1);
        }
        e.r.dotCount = static_cast<unsigned>(e.dots < 2 ? 2 : e.dots);
        e.r.hp01 = e.dotsInit > 0 ? clampf(static_cast<float>(e.dots) / static_cast<float>(e.dotsInit), 0.0f, 1.0f) : 0.0f;
        if (e.dots <= static_cast<int>(cfg_.destroyFraction * static_cast<float>(e.dotsInit))) destroyEnemy(e);
    }
}

// Motes: drift with drag and expire; inside the orb's range they are pulled in and absorbed on contact.
void World::stepMotes() {
    Entity& p = ents_[0];
    const float dt = cfg_.fixedDt;
    unsigned gained = 0;
    for (size_t i = 1; i < ents_.size(); ++i) {
        Entity& m = ents_[i];
        if (m.r.kind != PP_KIND_MOTE) continue;
        m.life -= dt;
        m.r.hp01 = m.maxHp > 0.0f ? clampf(m.life / m.maxHp, 0.0f, 1.0f) : 0.0f;
        if (m.life <= 0.0f) { m.remove = true; continue; }
        float dx = p.r.x - m.r.x, dy = p.r.y - m.r.y, d = det::length(dx, dy);
        float age = now() - m.r.spawnTime;
        bool inRange = d < cfg_.absorbRange + p.r.radius;
        float homing = (age < 0.2f || !inRange) ? 0.0f : clampf((age - 0.2f) / 0.4f, 0.0f, 1.0f);
        float drag = inRange ? 3.0f : 1.6f;
        m.vx -= m.vx * drag * dt; m.vy -= m.vy * drag * dt;
        if (d > 0.001f && homing > 0.0f) {
            float accel = 36.0f * homing;
            m.vx += dx / d * accel * dt; m.vy += dy / d * accel * dt;
        }
        float sp = det::length(m.vx, m.vy);
        float maxSp = cfg_.moteSpeed;
        if (sp > maxSp) { m.vx *= maxSp / sp; m.vy *= maxSp / sp; }
        m.r.x += m.vx * dt; m.r.y += m.vy * dt;
        if (d < p.r.radius + 0.12f && homing > 0.0f) {
            gained += static_cast<unsigned>(m.dots);
            m.remove = true;
        }
    }
    absorbed_ += gained;
    p.dots += static_cast<int>(gained);
    glow_ += static_cast<float>(gained) * 0.12f;
    if (glow_ > 1.6f) glow_ = 1.6f;
    glow_ -= glow_ * 3.0f * dt;
    stepPlayerCloud();
}

// The player's record: dot 0 is the orb, the rest is the ammo cloud; the cloud's radius grows gently with ammo.
void World::stepPlayerCloud() {
    Entity& p = ents_[0];
    if (p.dots < 0) p.dots = 0;
    int shown = p.dots > 600 ? 600 : p.dots;
    p.r.dotCount = 1u + static_cast<unsigned>(shown);
    float grow = 1.0f + static_cast<float>(shown) / 500.0f;
    p.r.scale = 0.45f * grow;
    p.r.radius = 0.45f;
    p.r.glow = glow_;
}

void World::step(const PPInput& in) {
    // 1. scripted events
    for (size_t i = 0; i < pending_.size(); ) {
        SceneEvent& ev = pending_[i];
        if (ev.tick <= tick_) {
            if (ev.op == 0) spawn(ev.kind, ev.shape, ev.tier, ev.x, ev.y, ev.scale);
            else if (ev.op == 1) hitAt(ev.x, ev.y, ev.scale, ev.aux);
            else if (ev.op == 2) killAt(ev.x, ev.y, ev.scale);
            pending_.erase(pending_.begin() + static_cast<long>(i));
        } else ++i;
    }
    stepPlayer(in);
    stepSpawner();
    stepEnemies();
    stepBullets();
    stepPickups();
    stepAutofire();
    stepHarvest();
    stepMotes();
    // 8. removal (stable, keeps index order)
    ents_.erase(std::remove_if(ents_.begin() + 1, ents_.end(), [](const Entity& e) { return e.remove; }), ents_.end());
    // enemies far outside the arena are dropped too (lost chasers after a game over)
    tick_++;
}

unsigned World::copyEntities(PPEntity* out, unsigned cap) const {
    unsigned n = static_cast<unsigned>(ents_.size()); if (n > cap) n = cap;
    for (unsigned i = 0; i < n; ++i) out[i] = ents_[i].r;
    return n;
}

void World::stats(PPStats& s) const {
    s.time = now(); s.tick = tick_;
    s.entityCount = static_cast<unsigned>(ents_.size());
    unsigned alive = 0;
    for (size_t i = 1; i < ents_.size(); ++i) if (ents_[i].r.kind == PP_KIND_ENEMY && ents_[i].r.deathTime < 0.0f) ++alive;
    s.enemiesAlive = alive; s.score = score_;
    s.wave = static_cast<unsigned>(now() / 30.0f) + 1;
    s.playerHp = clampf(ents_[0].hp, 0.0f, 1.0f);
    s.gameOver = gameOver_ ? 1 : 0;
    s.absorbed = absorbed_;
    s.ammo = ents_[0].dots < 0 ? 0u : static_cast<unsigned>(ents_[0].dots);
    unsigned motes = 0;
    for (size_t i = 1; i < ents_.size(); ++i) if (ents_[i].r.kind == PP_KIND_MOTE) ++motes;
    s.motes = motes;
}

uint64_t World::hash() const {
    uint64_t h = 1469598103934665603ULL;
    h = fnv1a(h, &tick_, sizeof(tick_));
    h = fnv1a(h, &score_, sizeof(score_));
    h = fnv1a(h, &absorbed_, sizeof(absorbed_));
    for (const Entity& e : ents_) { h = fnv1a(h, &e.r, sizeof(e.r)); h = fnv1a(h, &e.hp, sizeof(e.hp)); }
    h = fnv1a(h, &rngSpawn_.state, sizeof(rngSpawn_.state));
    h = fnv1a(h, &rngWeapon_.state, sizeof(rngWeapon_.state));
    return h;
}

unsigned sceneCount() { return sizeof(kScenes) / sizeof(kScenes[0]); }
const char* sceneName(unsigned id) { return id < sceneCount() ? kScenes[id].name : ""; }

}
