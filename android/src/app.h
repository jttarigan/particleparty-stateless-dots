// app.h — launch-argument helpers shared by bench.cpp and headless.cpp (the Swift code reads CommandLine.arguments the
// same way: the first occurrence of a flag wins; --set may repeat).
#pragma once
#include <cstdlib>
#include <fstream>
#include <initializer_list>
#include <sstream>
#include <string>
#include <sys/stat.h>
#include <vector>
#include "knobs.h"
#include "pp/pp_core.h"

struct Args {
    std::vector<std::string> a;
    bool has(const std::string& f) const { for (auto& s : a) if (s == f) return true; return false; }
    std::string value(const std::string& f, const std::string& def = "") const {
        for (size_t i = 0; i + 1 < a.size(); ++i) if (a[i] == f) return a[i + 1];
        return def;
    }
    mutable std::string bad;   // first unparseable value (CC-20261201-2 P2-5); callers refuse the launch when set
    void markBad(const std::string& f, const std::string& v) const { if (bad.empty()) bad = "bad value " + f + " " + v; }
    int intValue(const std::string& f, int def) const { std::string v = value(f); if (v.empty()) return def; char* e; long r = std::strtol(v.c_str(), &e, 10); if (*e) { markBad(f, v); return def; } return (int)r; }
    float floatValue(const std::string& f, float def) const { std::string v = value(f); if (v.empty()) return def; char* e; float r = std::strtof(v.c_str(), &e); if (*e) { markBad(f, v); return def; } return r; }
    std::vector<std::string> split(const std::string& v) const {
        std::vector<std::string> out; std::stringstream ss(v); std::string t;
        while (std::getline(ss, t, ',')) if (!t.empty()) out.push_back(t);
        return out;
    }
    std::vector<int> intList(const std::string& f, std::vector<int> def) const {
        std::string v = value(f); if (v.empty()) return def;
        std::vector<int> out;
        for (auto& t : split(v)) { if (t == "true") out.push_back(1); else if (t == "false") out.push_back(0); else { char* e; long r = std::strtol(t.c_str(), &e, 10); if (!*e) out.push_back((int)r); else markBad(f, v); } }
        return out.empty() ? def : out;
    }
    std::vector<float> floatList(const std::string& f, std::vector<float> def) const {
        std::string v = value(f); if (v.empty()) return def;
        std::vector<float> out;
        for (auto& t : split(v)) { char* e; float r = std::strtof(t.c_str(), &e); if (!*e) out.push_back(r); else markBad(f, v); }
        return out.empty() ? def : out;
    }
    // returns "" or the first bad --set (CC-20261201-2 P2-5: a typo must not fall back to the default silently)
    std::string applySets(Knobs& k) const {
        for (size_t i = 0; i < a.size(); ++i) {
            if (a[i] != "--set") continue;
            if (i + 1 >= a.size()) return "--set without a value";
            size_t eq = a[i + 1].find('=');
            if (eq == std::string::npos) return "--set " + a[i + 1];
            char* e; float v = std::strtof(a[i + 1].c_str() + eq + 1, &e);
            if (eq + 1 >= a[i + 1].size() || *e || !k.set(a[i + 1].substr(0, eq), v)) return "--set " + a[i + 1];
        }
        return "";
    }
    // returns "" or the first flag not in `known` (values never start with "--"); a repeated flag other than --set/--hit/--kill is
    // refused too, since only its first value would be used
    std::string badFlag(std::initializer_list<const char*> known) const {
        std::vector<std::string> seen;
        for (auto& s : a) {
            if (s.size() < 3 || s[0] != '-' || s[1] != '-') continue;
            bool ok = s == "--set" || s == "--size";
            for (const char* k : known) if (s == k) ok = true;
            if (!ok) return "unknown flag " + s;
            const bool repeatable = s == "--set" || s == "--hit" || s == "--kill";
            if (!repeatable) { for (auto& t : seen) if (t == s) return "repeated flag " + s; seen.push_back(s); }
        }
        return "";
    }
    void size(int* w, int* h) const {
        std::string s = value("--size");
        size_t x = s.find_first_of("xX");
        if (x == std::string::npos) return;
        int ww = std::atoi(s.substr(0, x).c_str()), hh = std::atoi(s.substr(x + 1).c_str());
        if (ww > 0 && hh > 0) { *w = ww; *h = hh; }
    }
};

inline void mkdirs(const std::string& path) {
    for (size_t i = 1; i <= path.size(); ++i)
        if (i == path.size() || path[i] == '/') mkdir(path.substr(0, i).c_str(), 0775);
}

inline int shapeIndex(const std::string& name) {
    char* e; long n = std::strtol(name.c_str(), &e, 10);
    if (!name.empty() && !*e) return n >= 0 && n < PP_SHAPE_COUNT ? (int)n : -1;
    for (unsigned i = 0; i < PP_SHAPE_COUNT; ++i) if (name == pp_shape_name(i)) return (int)i;
    return -1;
}

// DIR/status.txt: "running k/n", "done n" or "error ..." (the Mac driver judges a launch by its own folder only)
struct StatusFile {
    std::string path;
    explicit StatusFile(const std::string& dir) : path(dir + "/status.txt") {}
    void set(const std::string& s) const {   // temp + rename: a poll never reads a half-written line
        const std::string tmp = path + ".tmp";
        { std::ofstream o(tmp); o << s << "\n"; }
        std::rename(tmp.c_str(), path.c_str());
    }
};

int runBench(const Args& args);
int runCapture(const Args& args);
