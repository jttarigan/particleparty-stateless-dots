// game.h — owns the simulation core and the fixed-step clock (port of Game.swift).
#pragma once
#include <algorithm>
#include <cstdint>
#include "pp/pp_core.h"
#include "pp/pp_render.h"
#include "knobs.h"

class Game {
public:
    Game(uint64_t seed, int mode, const Knobs* k) {
        pp_config_default(&config);
        config.seed = seed;
        config.mode = (unsigned)mode;
        if (k) {
            config.assembleDuration = k->assembleDuration; config.delaySpread = k->delaySpread;
            config.deathDuration = k->deathSpread + k->deathLinger;
            config.absorbRange = k->absorbRange; config.absorbRate = k->absorbRate;
            config.destroyFraction = k->destroyFraction; config.moteSpeed = k->moteSpeed;
            config.hitKnock = k->hitKnock; config.moteLife = k->moteLife; config.fireRate = k->fireRate; config.enemySpeedMul = k->enemySpeedMul;
        }
        world = pp_world_create(&config);
        pp_world_stats(world, &stats);
    }
    ~Game() { pp_world_destroy(world); }
    Game(const Game&) = delete;
    Game& operator=(const Game&) = delete;

    PPWorld* world = nullptr;
    PPConfig config{};
    PPStats stats{};
    PPInput input{0, 0};
    double accumulator = 0;
    int generation = 0;
    uint64_t id = nextId();   // identity for the renderer's dot pool (Swift: ObjectIdentifier)

    double dt() const { return config.fixedDt; }
    float arenaW() const { return config.arenaHalfW * 2; }
    float arenaH() const { return config.arenaHalfH * 2; }

    int advance(double realDt, bool paused) {
        if (paused) return 0;
        accumulator += std::min(realDt, 0.25);
        int steps = 0;
        while (accumulator >= dt() && steps < 4) { pp_world_step(world, &input); accumulator -= dt(); steps += 1; }
        if (steps == 4) accumulator = 0;
        pp_world_stats(world, &stats);
        return steps;
    }
    void stepTicks(int n) {
        for (int i = 0; i < n; ++i) pp_world_step(world, &input);
        pp_world_stats(world, &stats);
    }
    float renderTime() const { return stats.time + (float)accumulator; }
    uint64_t stateHash() const { return pp_world_state_hash(world); }

    // Copies the entity records, applying the dot-count scale; returns the count and the total dots (Game.fill).
    int fill(PPEntity* buf, int cap, float dotScale, int dotOverride, int* dotsOut) const {
        int n = (int)pp_world_entities(world, buf, (unsigned)cap);
        int dots = 0;
        for (int i = 0; i < n; ++i) {
            unsigned c;
            if (dotOverride > 0 && buf[i].kind == PP_KIND_ENEMY) c = (unsigned)std::max(1, std::min(dotOverride, (int)PP_MAX_DOTS_PER_ENTITY));
            else if (dotOverride > 0 && buf[i].kind == PP_KIND_PLAYER) c = 1;
            else c = (unsigned)std::max(2.0f, std::min((float)buf[i].dotCount * dotScale, (float)PP_MAX_DOTS_PER_ENTITY));
            buf[i].dotCount = c;
            dots += (int)c;
        }
        if (dotsOut) *dotsOut = dots;
        return n;
    }

private:
    static uint64_t nextId() { static uint64_t n = 0; return ++n; }
};
