// knobs.h — every tunable of the look (port of apple/ParticleParty/Sources/Knobs.swift; same names, defaults and
// order, so `knobs` strings in the logs compare one-to-one with the Apple runs).
#pragma once
#include <cstdio>
#include <cstring>
#include <string>
#include "pp/pp_render.h"

struct Knobs {
    // dots
    float dotScale = 1.0f, dotSize = 0.034f, intensity = 1.5f, trailDt = 0.03f, trailScale = 0.25f;
    bool accent = true;
    // assembly
    float scatterRadius = 8.0f, assembleDuration = 0.9f, delaySpread = 2.0f, swirl = 0.6f;
    // flow
    float flowMul = 1.0f, deviation = 0.35f, helixMul = 1.2f, helixSpeedMul = 1.0f;
    // damage / death
    float hitRadius = 0.4f, hitPush = 0.9f, hitDirMix = 0.7f, hitFlinch = 0.15f, hitFlash = 1.5f;
    float stray = 0.15f, strayDist = 0.8f, burstSpeed = 4.0f, deathSpread = 0.8f, deathDecay = 2.8f, deathLinger = 2.0f;
    float wander = 0.6f, shotBias = 0.5f;
    // post
    float bloomStrength = 0.8f;
    bool bloomOn = true;
    int dotOverride = 0;
    float exposure = 1.0f, vignette = 0.4f, resolutionScale = 1.0f;
    int palette = 0;
    // method (evaluation 2): 0 stateless, 1 cpu, 2 compute
    int method = 0;
    int cpuThreads = 0;
    // CPU-baseline check (RE round 2, R2-06; default off = the evaluation 2 runs): cpuHeap 1 integrates in heap memory
    // and copies the new state into the mapped buffer; cpuPin >= 0 pins the integrating (calling) thread to that CPU
    int cpuHeap = 0, cpuPin = -1;
    float springK = 400.0f, springD = 40.0f;
    // game
    int mode = 0;
    float absorbRange = 2.6f, absorbRate = 8.0f, hitKnock = 6.0f, moteLife = 5.0f, fireRate = 8.0f, enemySpeedMul = 1.0f;
    float destroyFraction = 0.3f, moteSpeed = 11.0f;

    static const char* methodName(int m) { static const char* n[] = {"stateless", "cpu", "compute"}; return n[m < 0 || m > 2 ? 0 : m]; }
    static int methodIndex(const std::string& s) { for (int i = 0; i < 3; ++i) if (s == methodName(i)) return i; return -1; }

    PPFrameParams frameParams(float time, float viewW, float viewH, float ppu, unsigned maxDots, unsigned entityCount, float deathDuration) const {
        static const float metals[4][4] = {{0.95f, 0.45f, 0.16f, 1}, {0.78f, 0.85f, 1.00f, 1}, {1.00f, 0.72f, 0.22f, 1}, {1.00f, 0.97f, 0.90f, 1}};
        static const float reference[4][4] = {{1.00f, 0.60f, 0.20f, 1}, {1.00f, 0.78f, 0.35f, 1}, {1.00f, 0.72f, 0.22f, 1}, {1.00f, 0.95f, 0.85f, 1}};
        PPFrameParams p; std::memset(&p, 0, sizeof p);
        p.time = time; p.trailDt = trailDt; p.dotSize = dotSize; p.intensity = intensity;
        p.scatterRadius = scatterRadius; p.assembleDuration = assembleDuration; p.delaySpread = delaySpread; p.swirl = swirl;
        p.flowMul = flowMul; p.deviation = deviation; p.helixMul = helixMul; p.helixSpeedMul = helixSpeedMul;
        p.hitRadius = hitRadius; p.hitPush = hitPush; p.burstSpeed = burstSpeed; p.deathDuration = deathDuration;
        p.viewW = viewW; p.viewH = viewH; p.ppu = ppu; p.trailScale = trailScale;
        p.maxDots = maxDots; p.entityCount = entityCount; p.accentOn = accent ? 1u : 0u;
        p.deathSpread = deathSpread; p.deathDecay = deathDecay; p.deathLinger = deathLinger; p.wander = wander; p.shotBias = shotBias;
        p.hitDirMix = hitDirMix; p.hitFlinch = hitFlinch; p.hitFlash = hitFlash; p.stray = stray; p.strayDist = strayDist;
        p.method = (unsigned)method; p.springK = springK; p.springD = springD; p.dt = 1.0f / 60.0f;   // the renderer sets the real dt
        const float (*pal)[4] = palette == 0 ? metals : reference;
        for (int t = 0; t < 4; ++t) for (int c = 0; c < 4; ++c) p.colors[t * 4 + c] = pal[t][c];
        return p;
    }

    bool set(const std::string& n, float v) {
        struct F { const char* name; float Knobs::* f; };
        static const F fl[] = {
            {"dotScale", &Knobs::dotScale}, {"dotSize", &Knobs::dotSize}, {"intensity", &Knobs::intensity}, {"trailDt", &Knobs::trailDt},
            {"trailScale", &Knobs::trailScale}, {"scatterRadius", &Knobs::scatterRadius}, {"assembleDuration", &Knobs::assembleDuration},
            {"delaySpread", &Knobs::delaySpread}, {"swirl", &Knobs::swirl}, {"flowMul", &Knobs::flowMul}, {"deviation", &Knobs::deviation},
            {"helixMul", &Knobs::helixMul}, {"helixSpeedMul", &Knobs::helixSpeedMul}, {"hitRadius", &Knobs::hitRadius},
            {"hitPush", &Knobs::hitPush}, {"burstSpeed", &Knobs::burstSpeed}, {"deathSpread", &Knobs::deathSpread},
            {"deathDecay", &Knobs::deathDecay}, {"deathLinger", &Knobs::deathLinger}, {"wander", &Knobs::wander},
            {"shotBias", &Knobs::shotBias}, {"hitDirMix", &Knobs::hitDirMix}, {"hitFlinch", &Knobs::hitFlinch},
            {"hitFlash", &Knobs::hitFlash}, {"stray", &Knobs::stray}, {"strayDist", &Knobs::strayDist},
            {"absorbRange", &Knobs::absorbRange}, {"absorbRate", &Knobs::absorbRate}, {"destroyFraction", &Knobs::destroyFraction},
            {"moteSpeed", &Knobs::moteSpeed}, {"hitKnock", &Knobs::hitKnock}, {"moteLife", &Knobs::moteLife},
            {"fireRate", &Knobs::fireRate}, {"enemySpeedMul", &Knobs::enemySpeedMul}, {"bloomStrength", &Knobs::bloomStrength},
            {"exposure", &Knobs::exposure}, {"vignette", &Knobs::vignette}, {"resolutionScale", &Knobs::resolutionScale},
            {"springK", &Knobs::springK}, {"springD", &Knobs::springD}};
        for (const F& f : fl) if (n == f.name) { this->*(f.f) = v; return true; }
        if (n == "bloom") { bloomOn = v != 0; return true; }
        if (n == "dotOverride") { dotOverride = (int)v; return true; }
        if (n == "palette") { palette = (int)v; return true; }
        if (n == "accent") { accent = v != 0; return true; }
        if (n == "method") { method = v < 0 ? 0 : (v > 2 ? 2 : (int)v); return true; }
        if (n == "cpuThreads") { cpuThreads = (int)v; return true; }
        if (n == "cpuHeap") { cpuHeap = v <= 0 ? 0 : (v >= 2 ? 2 : 1); return true; }   // 2: also the records + ranges
        if (n == "cpuPin") { cpuPin = v < 0 ? -1 : (int)v; return true; }
        return false;
    }

    // Swift's Float.description for the knob range: the shortest decimal that reads back as the same float, fixed
    // notation with at least one decimal ("400.0", "0.034"); exponent form below 1e-4 or from 2^24 up, as Swift does
    static std::string swiftFloat(float x) {
        char b[64];
        double a = x < 0 ? -(double)x : (double)x;
        if (x == 0) return "0.0";
        if (a < 1e-4 || a >= 16777216.0) {
            for (int p = 1; p <= 9; ++p) { std::snprintf(b, sizeof b, "%.*e", p - 1, (double)x); if (std::strtof(b, nullptr) == x) break; }
            return b;
        }
        int d = 0;
        for (; d <= 12; ++d) { std::snprintf(b, sizeof b, "%.*f", d, (double)x); if (std::strtof(b, nullptr) == x) break; }
        std::string v = b;
        if (d == 0) v += ".0";
        return v;
    }

    // name=value pairs, the same order and number format as Knobs.summary in Swift ("\(Float)": shortest round-trip)
    std::string summary() const {
        struct P { const char* n; float v; };
        const P ps[] = {
            {"dotScale", dotScale}, {"dotSize", dotSize}, {"intensity", intensity}, {"trailDt", trailDt}, {"trailScale", trailScale},
            {"scatterRadius", scatterRadius}, {"assembleDuration", assembleDuration}, {"delaySpread", delaySpread}, {"swirl", swirl},
            {"flowMul", flowMul}, {"deviation", deviation}, {"helixMul", helixMul}, {"helixSpeedMul", helixSpeedMul},
            {"hitRadius", hitRadius}, {"hitPush", hitPush}, {"burstSpeed", burstSpeed},
            {"deathSpread", deathSpread}, {"deathDecay", deathDecay}, {"deathLinger", deathLinger}, {"wander", wander}, {"shotBias", shotBias},
            {"hitDirMix", hitDirMix}, {"hitFlinch", hitFlinch}, {"hitFlash", hitFlash}, {"stray", stray}, {"strayDist", strayDist},
            {"absorbRange", absorbRange}, {"absorbRate", absorbRate}, {"destroyFraction", destroyFraction}, {"moteSpeed", moteSpeed},
            {"hitKnock", hitKnock}, {"moteLife", moteLife}, {"fireRate", fireRate}, {"enemySpeedMul", enemySpeedMul},
            {"bloomStrength", bloomStrength}, {"exposure", exposure}, {"vignette", vignette}, {"resolutionScale", resolutionScale},
            {"palette", (float)palette}, {"accent", accent ? 1.0f : 0.0f}, {"bloom", bloomOn ? 1.0f : 0.0f}, {"dotOverride", (float)dotOverride},
            {"method", (float)method}, {"cpuThreads", (float)cpuThreads}, {"springK", springK}, {"springD", springD}};
        std::string s;
        for (const P& p : ps) {
            std::string v = swiftFloat(p.v);
            if (!s.empty()) s += ' ';
            s += p.n; s += '='; s += v;
        }
        if (cpuHeap) s += " cpuHeap=" + std::to_string(cpuHeap);   // only when set: the evaluation 2 knob strings stay unchanged
        if (cpuPin >= 0) s += " cpuPin=" + std::to_string(cpuPin);
        return s;
    }
};
