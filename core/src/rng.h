// rng.h — PCG32 with independent streams, so one subsystem's draws never perturb another's.
#pragma once
#include <cstdint>

namespace pp {

enum RngStream : uint64_t { RNG_STREAM_SPAWN = 1, RNG_STREAM_WEAPON = 2, RNG_STREAM_SANDBOX = 3, RNG_STREAM_SEEDS = 4, RNG_STREAM_ENEMY = 5 };

struct Rng {
    uint64_t state = 0, inc = 0;
    Rng() = default;
    Rng(uint64_t seed, uint64_t stream) { seedWith(seed, stream); }
    void seedWith(uint64_t seed, uint64_t stream) {
        state = 0; inc = (stream << 1u) | 1u; next(); state += seed; next();
    }
    uint32_t next() {
        uint64_t old = state;
        state = old * 6364136223846793005ULL + inc;
        uint32_t xorshifted = static_cast<uint32_t>(((old >> 18u) ^ old) >> 27u);
        uint32_t rot = static_cast<uint32_t>(old >> 59u);
        return (xorshifted >> rot) | (xorshifted << ((-rot) & 31u));
    }
    float unit() { return static_cast<float>(next() >> 8) * (1.0f / 16777216.0f); }   // [0,1)
    float range(float lo, float hi) { return lo + (hi - lo) * unit(); }
    uint32_t below(uint32_t n) { return n == 0 ? 0 : next() % n; }
};

inline uint64_t fnv1a(uint64_t h, const void* data, size_t n) {
    const unsigned char* p = static_cast<const unsigned char*>(data);
    for (size_t i = 0; i < n; ++i) { h ^= p[i]; h *= 1099511628211ULL; }
    return h;
}

}
