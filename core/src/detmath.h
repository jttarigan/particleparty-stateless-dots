// detmath.h — deterministic sin/cos for the simulation. libm differs between Apple and bionic and between
// optimisation levels (clang fuses sinf/cosf pairs), so the core uses these plain float polynomials instead.
// Cephes single-precision coefficients (public domain). Needs -ffp-contract=off and no -ffast-math.
#pragma once
#include <cmath>

namespace pp { namespace det {

constexpr float kPi = 3.14159265358979323846f;
constexpr float kTwoPi = 6.28318530717958647692f;

namespace detail {
constexpr float kTwoOPi = 0.63661977236758134308f;
constexpr float kDP1 = 0.78515625f * 2.0f;
constexpr float kDP2 = 2.4187564849853515625e-4f * 2.0f;
constexpr float kDP3 = 3.77489497744594108e-8f * 2.0f;
inline float sinPoly(float r) { float z = r * r; return ((-1.9515295891e-4f * z + 8.3321608736e-3f) * z - 1.6666654611e-1f) * z * r + r; }
inline float cosPoly(float r) { float z = r * r; return ((2.443315711809948e-5f * z - 1.388731625493765e-3f) * z + 4.166664568298827e-2f) * z * z - 0.5f * z + 1.0f; }
inline float reduce(float x, int& q) {
    float k = std::floor(x * kTwoOPi + 0.5f);
    q = static_cast<int>(k) & 3;
    return ((x - k * kDP1) - k * kDP2) - k * kDP3;
}
}

inline float sin(float x) {
    int q; float r = detail::reduce(x, q);
    switch (q) { case 0: return detail::sinPoly(r); case 1: return detail::cosPoly(r); case 2: return -detail::sinPoly(r); default: return -detail::cosPoly(r); }
}
inline float cos(float x) {
    int q; float r = detail::reduce(x, q);
    switch (q) { case 0: return detail::cosPoly(r); case 1: return -detail::sinPoly(r); case 2: return -detail::cosPoly(r); default: return detail::sinPoly(r); }
}
inline float sqrt(float x) { return std::sqrt(x); }   // IEEE-exact
inline float length(float x, float y) { return std::sqrt(x * x + y * y); }

} }
