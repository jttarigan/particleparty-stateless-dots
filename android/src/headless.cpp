// headless.cpp — offscreen capture for the legibility evaluation, a port of Headless in Capture.swift:
//   --capture out.png [--scene grid|boss|swarm|N] [--tick T] [--shooter|--game] [--seed S] [--size WxH] [--method M] [--warm F]
//             [--hit T[:damage]] [--kill T] [--set knob=value ...] [--field N --shape S [--tier T] [--scale X] [--dots-per-entity D]]
//             [--validate [--sync-validate]] [--compression default|off]   (diagnostics, see vk_renderer.h)
// A relative out path is under <files>/captures. Writes the PNG, a sidecar .txt (state hash, timing) and, with --field,
// a sidecar .json with the view and every enemy's record, exactly as the Apple build does.
#include <algorithm>
#include <cstdio>
#include <fstream>
#include <string>
#include <vector>
#include <zlib.h>
#include "app.h"
#include "game.h"
#include "knobs.h"
#include "platform.h"
#include "vk_renderer.h"

namespace {
// 8-bit RGB PNG (the Apple capture drops alpha too: CGImage noneSkipFirst)
bool writePNG(const std::vector<uint8_t>& rgba, int w, int h, const std::string& path) {
    std::vector<uint8_t> raw;
    raw.reserve((size_t)(w * 3 + 1) * h);
    for (int y = 0; y < h; ++y) {
        raw.push_back(0);
        const uint8_t* p = &rgba[(size_t)y * w * 4];
        for (int x = 0; x < w; ++x) { raw.push_back(p[x * 4]); raw.push_back(p[x * 4 + 1]); raw.push_back(p[x * 4 + 2]); }
    }
    uLongf zlen = compressBound((uLong)raw.size());
    std::vector<uint8_t> z(zlen);
    if (compress2(z.data(), &zlen, raw.data(), (uLong)raw.size(), 6) != Z_OK) return false;
    z.resize(zlen);
    FILE* f = std::fopen(path.c_str(), "wb");
    if (!f) return false;
    auto be32 = [](uint8_t* b, uint32_t v) { b[0] = v >> 24; b[1] = v >> 16; b[2] = v >> 8; b[3] = v; };
    auto chunk = [&](const char* type, const uint8_t* data, size_t n) {
        uint8_t len[4]; be32(len, (uint32_t)n); std::fwrite(len, 1, 4, f);
        std::fwrite(type, 1, 4, f); if (n) std::fwrite(data, 1, n, f);
        uLong crc = crc32(0, (const Bytef*)type, 4); if (n) crc = crc32(crc, data, (uInt)n);
        uint8_t c[4]; be32(c, (uint32_t)crc); std::fwrite(c, 1, 4, f);
    };
    static const uint8_t sig[8] = {137, 80, 78, 71, 13, 10, 26, 10};
    std::fwrite(sig, 1, 8, f);
    uint8_t ihdr[13]; be32(ihdr, (uint32_t)w); be32(ihdr + 4, (uint32_t)h); ihdr[8] = 8; ihdr[9] = 2; ihdr[10] = ihdr[11] = ihdr[12] = 0;
    chunk("IHDR", ihdr, 13);
    const uint8_t srgb = 0; chunk("sRGB", &srgb, 1);
    chunk("IDAT", z.data(), z.size());
    chunk("IEND", nullptr, 0);
    return std::fclose(f) == 0;
}

std::string stem(const std::string& p) { size_t d = p.find_last_of('.'), s = p.find_last_of('/'); return (d == std::string::npos || (s != std::string::npos && d < s)) ? p : p.substr(0, d); }
std::string base(const std::string& p) { size_t s = p.find_last_of('/'); return s == std::string::npos ? p : p.substr(s + 1); }
}  // namespace

int runCapture(const Args& args) {
    std::string out = args.value("--capture");
    std::string capDir = platform::filesDir() + "/captures";
    if (out.empty() || out[0] != '/') out = capDir + "/" + out;
    mkdirs(out.substr(0, out.find_last_of('/')));
    StatusFile status(out.substr(0, out.find_last_of('/')));
    status.set("starting");   // never leave an older "done" in place (CC-20261201-2 P2-1)
    Knobs knobs;
    std::string bad = args.badFlag({"--capture", "--compression", "--dots-per-entity", "--field", "--game", "--harvest", "--hit", "--kill",
        "--method", "--scale", "--scene", "--seed", "--shape", "--shooter", "--survival", "--sync-validate", "--tick", "--tier", "--validate", "--warm"});
    if (bad.empty()) bad = args.applySets(knobs);
    if (!bad.empty()) { platform::log("%s", bad.c_str()); status.set("error " + bad); return 2; }
    const uint64_t seed = (uint64_t)std::strtoull(args.value("--seed", "12345").c_str(), nullptr, 10);   // bad input -> 0, logged in the sidecar
    const int mode = (args.has("--harvest") || args.has("--game")) ? 2 : ((args.has("--survival") || args.has("--shooter")) ? 1 : 0);
    const int tick = args.intValue("--tick", 120);
    const int warm = std::min(args.intValue("--warm", 0), tick);
    if (args.has("--method")) {
        int m = Knobs::methodIndex(args.value("--method"));
        if (m < 0) { platform::log("unknown method"); status.set("error unknown method"); return 2; }
        knobs.method = m;
    }
    int width = 1170, height = 2532;
    args.size(&width, &height);
    (void)args.intValue("--field", 0); (void)args.intValue("--tier", 0); (void)args.floatValue("--scale", 0); (void)args.intValue("--dots-per-entity", 1);
    if (!args.bad.empty()) { platform::log("%s", args.bad.c_str()); status.set("error " + args.bad); return 2; }
    Game game(seed, mode, &knobs);
    int fieldShape = -1;
    if (args.has("--field")) {
        const std::string sn = args.value("--shape", "ring");
        int sh = shapeIndex(sn);
        if (sh < 0) { platform::log("unknown shape %s", sn.c_str()); status.set("error unknown shape"); return 2; }
        fieldShape = sh;
        pp_world_spawn_field(game.world, (unsigned)args.intValue("--field", 0), (unsigned)sh, (unsigned)args.intValue("--tier", 0), args.floatValue("--scale", 0), 0);
        if (args.has("--dots-per-entity")) knobs.dotOverride = std::min(std::max(args.intValue("--dots-per-entity", 1), 1), (int)PP_MAX_DOTS_PER_ENTITY);
    } else if (args.has("--scene")) {
        const std::string s = args.value("--scene");
        char* e; long id = std::strtol(s.c_str(), &e, 10);
        int sid = -1;
        if (!s.empty() && !*e) sid = (int)id;
        else for (unsigned i = 0; i < pp_scene_count(); ++i) if (s == pp_scene_name(i)) sid = (int)i;
        if (sid < 0) { platform::log("unknown scene %s", s.c_str()); status.set("error unknown scene"); return 2; }
        pp_world_run_scene(game.world, (unsigned)sid);
    }
    VkRenderer renderer;
    std::string err;
    const bool validate = args.has("--validate");
    // eval 3 repro diagnostics (x6p 11-28): --sync-validate (with --validate), --compression default|off
    renderer.syncValidation = args.has("--sync-validate");
    if (args.has("--compression")) {
        const std::string cm = args.value("--compression");
        if (cm == "default") renderer.compressionMode = 0;
        else if (cm == "off") renderer.compressionMode = 1;
        else { platform::log("unknown --compression %s", cm.c_str()); status.set("error unknown compression"); return 2; }
    }
    if (!renderer.init(&err, validate, stem(out) + ".validation.txt")) { platform::log("no Vulkan device: %s", err.c_str()); status.set("error vulkan " + err); return 3; }

    // scripted hits and kills (paper Fig. 1): `--hit T[:damage]` and `--kill T`, repeatable; they hit every enemy, the
    // hit coming from 0.5 units left of the first enemy
    struct Ev { int t; bool kill; float dmg; };
    std::vector<Ev> events;
    for (size_t j = 0; j + 1 < args.a.size(); ++j) {
        if (args.a[j] == "--hit") { const std::string& v = args.a[j + 1]; size_t c = v.find(':'); events.push_back({std::atoi(v.c_str()), false, c == std::string::npos ? 1.0f : std::strtof(v.c_str() + c + 1, nullptr)}); }
        if (args.a[j] == "--kill") events.push_back({std::atoi(args.a[j + 1].c_str()), true, 0});
    }
    std::stable_sort(events.begin(), events.end(), [](const Ev& x, const Ev& y) { return x.t < y.t; });
    std::vector<PPEntity> buf(VkRenderer::maxEntities);
    auto firstEnemy = [&](float* x, float* y) {
        int n = game.fill(buf.data(), VkRenderer::maxEntities, knobs.dotScale, knobs.dotOverride, nullptr);
        for (int i = 0; i < n; ++i) if (buf[(size_t)i].kind == PP_KIND_ENEMY) { *x = buf[(size_t)i].x; *y = buf[(size_t)i].y; return; }
        *x = 0; *y = 0;
    };
    const double t0 = platform::nowMs();
    int at = 0;
    for (const Ev& ev : events) {
        if (ev.t > tick - warm) continue;
        game.stepTicks(ev.t - at); at = ev.t;
        float ex, ey; firstEnemy(&ex, &ey);
        if (!ev.kill) pp_world_hit_at(game.world, ex - 0.5f, ey, 1e6f, ev.dmg); else pp_world_kill_at(game.world, ex, ey, 1e6f);
    }
    game.stepTicks(tick - warm - at);
    if (warm > 0 && renderer.makeOffscreenTarget(width, height)) {
        for (int i = 0; i < warm; ++i) { game.stepTicks(1); renderer.benchFrame(game, knobs, true, nullptr); }
    }
    const double simMs = platform::nowMs() - t0;
    std::vector<uint8_t> rgba;
    if (renderer.failed() || !renderer.capture(game, knobs, width, height, &rgba)) { platform::log("capture failed %s", renderer.error.c_str()); status.set("error capture " + renderer.error); return 4; }
    const bool ok = writePNG(rgba, width, height, out);
    char hash[20]; std::snprintf(hash, sizeof hash, "%016llx", (unsigned long long)game.stateHash());
    char b[2048];
    std::snprintf(b, sizeof b,
                  "capture %s\ncore %s device %s os %s\nseed %llu mode %d tick %d warm %d method %s simTime %g size %dx%d\n"
                  "entities %d dots %d stateHash %s\nscore %u absorbed %u ammo %u motes %u enemies %u hp %g\nsimMs %.2f gpuMs %.3f\n"
                  "gpu %s driver %s %s vulkan %s build %s\n",
                  base(out).c_str(), PP_CORE_VERSION_STRING, platform::deviceModel().c_str(), platform::osVersion().c_str(),
                  (unsigned long long)seed, mode, tick, warm, Knobs::methodName(knobs.method), (double)game.stats.time, width, height,
                  renderer.lastInfo.entities, renderer.lastInfo.dots, hash, game.stats.score, game.stats.absorbed, game.stats.ammo,
                  game.stats.motes, game.stats.enemiesAlive, (double)game.stats.playerHp, simMs, renderer.lastGpuMs,
                  renderer.gpuName.c_str(), renderer.driverName.c_str(), renderer.driverInfo.c_str(), renderer.apiVersion.c_str(), platform::buildString().c_str());
    std::string info = std::string(b) + "knobs " + knobs.summary();
    if (renderer.syncValidation) info += "\nsyncValidation 1";
    if (renderer.compressionMode >= 0)
        info += std::string("\ncompression ") + (renderer.compressionMode == 1 ? "off" : "default") + " " + renderer.compressionReport;
    if (validate) info += "\nvalidationErrors " + std::to_string(renderer.validationErrors());   // CC-20261201-2 P2-2
    bool sidecarsOk;
    { std::ofstream so(stem(out) + ".txt"); so << info; so.close(); sidecarsOk = (bool)so; }
    if (fieldShape >= 0) {
        int n = game.fill(buf.data(), VkRenderer::maxEntities, knobs.dotScale, knobs.dotOverride, nullptr);
        const float ppu = std::min((float)width / game.arenaW(), (float)height / game.arenaH());
        std::string ents;
        for (int i = 0; i < n; ++i) {
            const PPEntity& e = buf[(size_t)i];
            if (e.kind != PP_KIND_ENEMY) continue;
            char eb[256];
            std::snprintf(eb, sizeof eb, "{\"x\":%.6f,\"y\":%.6f,\"rot\":%.6f,\"scale\":%.6f,\"shape\":%u,\"dots\":%u,\"spawnTime\":%.4f,\"deathTime\":%.4f}",
                          e.x, e.y, e.rot, e.scale, e.shape, e.dotCount, e.spawnTime, e.deathTime);
            if (!ents.empty()) ents += ",";
            ents += eb;
        }
        char hb[512];
        std::snprintf(hb, sizeof hb, "{\"width\":%d,\"height\":%d,\"ppu\":%.6f,\"time\":%.6f,\"tick\":%d,\"shape\":\"%s\",\"dotSize\":%.6f,\"method\":\"%s\",\"entities\":[",
                      width, height, ppu, (double)game.renderTime(), tick, pp_shape_name((unsigned)fieldShape), knobs.dotSize, Knobs::methodName(knobs.method));
        { std::ofstream so(stem(out) + ".json"); so << hb << ents << "]}\n"; so.close(); sidecarsOk = sidecarsOk && (bool)so; }
    }
    platform::log("%s", info.c_str());
    if (!ok) { platform::log("png write failed"); status.set("error png"); return 5; }
    if (!sidecarsOk) { platform::log("sidecar write failed"); status.set("error sidecar"); return 5; }
    status.set("done capture " + base(out) + (validate ? " validation-errors " + std::to_string(renderer.validationErrors()) : ""));
    return 0;
}
