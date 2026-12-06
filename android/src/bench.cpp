// bench.cpp — offscreen cost benchmark, a port of apple/ParticleParty/Sources/Bench.swift (same flags, same run list,
// same warm-up / pass / summary logic and the same summary.csv columns, with Android columns appended at the end).
//
//   --bench DIR [--label L] [--entities E,..] [--dots-per-entity d,..] [--dots D,..] [--shape ring] [--tier 0]
//         [--scale S] [--jitter J] [--dot-size s,..] [--res r,..] [--bloom 1,0] [--phase flow|assemble|death]
//         [--tick T] [--frames F] [--min-ms M] [--warm-ms W] [--inflight 1|3] [--repeat R] [--size WxH] [--seed S] [--cpu-spin-us U]
//         [--method stateless|cpu|compute] [--threads N] [--set knob=v ...]
// Android-only controls (off by default, so a default run is the Apple protocol):
//         [--shuffle SEED]  run the run list in a seeded random order (counterbalancing; the run index stays the list index)
//         [--cooldown-ms C] sleep C ms before every run's warm-up (thermal recovery between configurations)
//         [--validate]      Khronos validation (validation APK only; the timings are then meaningless)
//         [--compression off]  every render target created with VK_EXT_image_compression_control DISABLED (RE round 2
//                           N1, x6p); the driver's resulting flags per target go into each run's header. Absent = driver default,
//                           exactly the evaluation 2 path (the extension is not even enabled).
// DIR is relative to <files>/bench (adb pull /sdcard/Android/data/com.josta.particleparty/files/bench/DIR).
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <random>
#include <sstream>
#include <string>
#include <sys/stat.h>
#include <thread>
#include <vector>
#include "app.h"
#include "game.h"
#include "knobs.h"
#include "platform.h"
#include "vk_renderer.h"

namespace {
struct Run { int entities, dotsPerEntity; float dotSize, res; bool bloom; int repeatIndex; };

std::string fmt(const char* f, double v) { char b[64]; std::snprintf(b, sizeof b, f, v); return b; }
std::string csvField(const std::string& s) {   // RFC 4180: quote on , space " CR LF; double inner quotes
    if (s.find_first_of(", \"\r\n") == std::string::npos) return s;
    std::string o = "\"";
    for (char c : s) { if (c == '"') o += '"'; o += (c == '\r' || c == '\n') ? ' ' : c; }
    return o + "\"";
}
bool parseU64(const std::string& v, uint64_t* out) { if (v.empty()) return false; char* e; unsigned long long r = std::strtoull(v.c_str(), &e, 10); if (*e) return false; *out = r; return true; }
double q(std::vector<double> a, double p) {
    if (a.empty()) return NAN;   // no valid value is "nan" in the summary, never 0 (CC-20261201-2 P2-6)
    std::sort(a.begin(), a.end());
    return a[std::min(a.size() - 1, (size_t)((double)(a.size() - 1) * p + 0.5))];
}
}  // namespace

int runBench(const Args& args) {
    std::string dirArg = args.value("--bench");
    std::string root = platform::filesDir() + "/bench";
    std::string dir = (dirArg == "default" || dirArg == "-") ? root : (dirArg[0] == '/' ? dirArg : root + "/" + dirArg);
    mkdirs(dir);
    StatusFile status(dir);
    status.set("starting");   // never leave an older "done" in place (CC-20261201-2 P2-1)
    const std::string label = args.value("--label", "bench");
    const std::string method = args.value("--method", "stateless");
    const int methodIndex = Knobs::methodIndex(method);
    if (methodIndex < 0) { platform::log("unknown method %s", method.c_str()); status.set("error unknown method"); return 2; }

    Knobs knobs;
    knobs.method = methodIndex;
    knobs.cpuThreads = args.intValue("--threads", 0);
    // refuse typos instead of running defaults (CC-20261201-2 P2-5)
    std::string bad = args.badFlag({"--bench", "--bloom", "--cooldown-ms", "--cpu-spin-us", "--dot-size", "--dots-per-entity", "--dots",
        "--entities", "--frames", "--inflight", "--jitter", "--label", "--method", "--min-ms", "--phase", "--repeat", "--res", "--scale",
        "--seed", "--shape", "--shuffle", "--threads", "--tick", "--tier", "--validate", "--warm-ms", "--compression"});
    if (bad.empty()) bad = args.applySets(knobs);
    if (!bad.empty()) { platform::log("%s", bad.c_str()); status.set("error " + bad); return 2; }
    // CC-20261201-5 F4: the pin applies to the calling thread only, so it needs exactly one integrating thread
    if (knobs.cpuPin >= 0 && (knobs.cpuThreads != 1 || knobs.cpuPin >= 64)) { platform::log("cpuPin needs --threads 1 and a CPU < 64"); status.set("error cpuPin needs --threads 1"); return 2; }
    if (knobs.method != methodIndex) { platform::log("--set method is not allowed (use --method)"); status.set("error --set method"); return 2; }
    uint64_t seed = 0;
    if (!parseU64(args.value("--seed", "12345"), &seed)) { platform::log("bad --seed"); status.set("error bad --seed"); return 2; }
    const std::string shapeName = args.value("--shape", "ring");
    const int shape = shapeIndex(shapeName);
    if (shape < 0) { platform::log("unknown shape %s", shapeName.c_str()); status.set("error unknown shape"); return 2; }
    const int tier = args.intValue("--tier", 0);
    const float scale = args.floatValue("--scale", 0), jitter = args.floatValue("--jitter", 0);
    const std::string phase = args.value("--phase", "flow");
    if (phase != "flow" && phase != "assemble" && phase != "death") { platform::log("unknown phase %s", phase.c_str()); status.set("error unknown phase"); return 2; }
    const int defTick = phase == "assemble" ? 10 : 240, defFrames = phase == "assemble" ? 150 : (phase == "death" ? 120 : 300);
    const int tick0 = args.intValue("--tick", defTick), frames = args.intValue("--frames", defFrames);
    const double warmMs = args.floatValue("--warm-ms", 500), minMs = args.floatValue("--min-ms", 1000);
    const int inflight = args.intValue("--inflight", 1);
    const double spinUs = args.floatValue("--cpu-spin-us", 0);
    auto spin = [&] { if (spinUs > 0) { double t = platform::nowMs() + spinUs / 1e3; while (platform::nowMs() < t) {} } };
    // only serialized frames are supported: the compute path's single gpuState buffer has no cross-frame barrier for
    // pipelined frames (CC-20261201-1 R2); every planned run uses --inflight 1
    if (inflight != 1) { platform::log("--inflight %d not supported", inflight); status.set("error --inflight must be 1"); return 2; }
    const bool serialized = true;
    const int repeats = args.intValue("--repeat", 1);
    const double cooldownMs = args.floatValue("--cooldown-ms", 0);
    int width = 1170, height = 2532;
    args.size(&width, &height);

    std::vector<int> entitiesList = args.intList("--entities", {100});
    std::vector<int> totals = args.intList("--dots", {});
    std::vector<int> perEntityList = args.intList("--dots-per-entity", {});
    std::vector<float> dotSizes = args.floatList("--dot-size", {knobs.dotSize});
    std::vector<float> resList = args.floatList("--res", {knobs.resolutionScale});
    std::vector<int> bloomList = args.intList("--bloom", {knobs.bloomOn ? 1 : 0});

    std::vector<Run> runs;
    for (int r = 0; r < repeats; ++r)
        for (int e : entitiesList) {
            std::vector<int> perEntity = perEntityList;
            if (!totals.empty()) { perEntity.clear(); for (int t : totals) perEntity.push_back(std::max(1, (int)std::lround((double)t / e))); }
            if (perEntity.empty()) perEntity = {220};
            for (int d : perEntity) for (float s : dotSizes) for (float res : resList) for (int b : bloomList)
                runs.push_back({e, d, s, res, b != 0, r});
        }
    std::vector<int> order(runs.size());
    for (size_t i = 0; i < order.size(); ++i) order[i] = (int)i;
    const std::string shuffle = args.value("--shuffle");
    if (args.has("--shuffle")) {
        uint64_t sh = 0;
        if (!parseU64(shuffle, &sh)) { platform::log("bad --shuffle"); status.set("error bad --shuffle"); return 2; }
        std::mt19937 rng((uint32_t)sh); std::shuffle(order.begin(), order.end(), rng);
    }
    if (!args.bad.empty()) { platform::log("%s", args.bad.c_str()); status.set("error " + args.bad); return 2; }
    if (frames <= 0 || repeats <= 0) { status.set("error --frames and --repeat must be > 0"); return 2; }
    for (const Run& r : runs) if (r.entities <= 0 || r.entities + 1 > VkRenderer::maxEntities) {   // + the player (CC-20261201-2 P2-8)
        status.set("error entities " + std::to_string(r.entities) + " outside 1.." + std::to_string(VkRenderer::maxEntities - 1)); return 2;
    }
    for (const Run& r : runs) if (r.dotsPerEntity > (int)PP_MAX_DOTS_PER_ENTITY) {   // never clamp silently
        platform::log("dots per entity %d > %d", r.dotsPerEntity, (int)PP_MAX_DOTS_PER_ENTITY);
        status.set("error dots per entity " + std::to_string(r.dotsPerEntity) + " > " + std::to_string((int)PP_MAX_DOTS_PER_ENTITY)); return 2;
    }

    VkRenderer renderer;
    std::string err;
    const bool validate = args.has("--validate");
    if (args.has("--compression")) {   // N1: only "off" in bench (the default arm passes no flag at all)
        if (args.value("--compression") != "off") { platform::log("--compression must be off in bench"); status.set("error --compression must be off"); return 2; }
        renderer.compressionMode = 1;
    }
    if (!renderer.init(&err, validate, dir + "/validation.txt")) { platform::log("no Vulkan device: %s", err.c_str()); status.set("error vulkan " + err); return 3; }
    if (!renderer.makeOffscreenTarget(width, height)) { platform::log("no target"); status.set("error target"); return 3; }
    const std::string gpu = renderer.gpuName;

    const std::string summaryPath = dir + "/summary.csv";
    {
        struct stat st;
        if (stat(summaryPath.c_str(), &st) != 0) {
            std::ofstream h(summaryPath);
            h << "utc,device,os,build,core,gpu,method,label,run,repeat,phase,shape,tier,entities,dotsPerEntity,dots,maxDots,instances,dotSize,resScale,width,height,bloom,tick0,frames,passes,inflight,gpuP50,gpuP95,gpuMean,gpuMin,cpuP50,cpuP95,simP50,wallMsPerFrame,stateHash,knobs,powerStart,powerEnd,threads,stateBytes,uploadBytes"
                 ",vkApi,driverName,driverInfo,driverVersion,vendorId,deviceId,timestampBits,timestampPeriodNs,workgroup,hostMemory,fingerprint,order,cooldownMs,gpuValid\n";
        }
    }
    platform::log("bench %s: %zu runs, method %s, passes of %d frames until %d ms (warm-up %d ms), inflight %d, %dx%d, phase %s, device %s, gpu %s, driver %s %s",
                  label.c_str(), runs.size(), method.c_str(), frames, (int)minMs, (int)warmMs, inflight, width, height, phase.c_str(),
                  platform::deviceModel().c_str(), gpu.c_str(), renderer.driverName.c_str(), renderer.driverInfo.c_str());
    status.set("running 0/" + std::to_string(runs.size()));

    auto makeWorld = [&](const Run& run, bool toPhase) {
        Game* game = new Game(seed, 0, &knobs);
        pp_world_spawn_field(game->world, (unsigned)run.entities, (unsigned)shape, (unsigned)tier, scale, jitter);
        game->stepTicks(toPhase ? tick0 : 240);
        if (toPhase && phase == "death") { pp_world_kill_at(game->world, 0, 0, 1000); game->stepTicks(5); }
        return game;
    };

    for (size_t oi = 0; oi < order.size(); ++oi) {
        const int ri = order[oi];
        const Run& run = runs[(size_t)ri];
        if (cooldownMs > 0) std::this_thread::sleep_for(std::chrono::milliseconds((long)cooldownMs));
        const std::string powerStart = platform::powerState();
        knobs.dotSize = run.dotSize; knobs.resolutionScale = run.res; knobs.bloomOn = run.bloom;
        knobs.dotOverride = std::min(run.dotsPerEntity, (int)PP_MAX_DOTS_PER_ENTITY);
        // warm-up on a flow-state world (pipeline state, texture allocation, GPU clocks)
        {
            Game* warm = makeWorld(run, false);
            double w0 = platform::nowMs();
            int warmFrames = 0;
            while (platform::nowMs() - w0 < warmMs || warmFrames < 30) {
                warm->stepTicks(1); spin(); warmFrames += 1;
                renderer.benchFrame(*warm, knobs, serialized, nullptr);
            }
            renderer.drain();
            delete warm;
        }
        if (renderer.failed()) { status.set("error vulkan " + renderer.error + " (run " + std::to_string(oi) + ")"); return 4; }
        std::vector<double> gpuAll, cpuAll, simAll;
        std::string rows;
        int passes = 0;
        double wallTotal = 0;
        VkRenderer::FrameInfo info = renderer.lastInfo;
        std::string hash;
        int invalidGpu = 0;
        renderer.takeCpusSeen();   // the measured passes only
        while (passes == 0 || wallTotal < minMs) {
            Game* game = makeWorld(run, true);
            std::vector<double> gpu((size_t)frames, NAN), cpu((size_t)frames, 0), sim((size_t)frames, 0);
            std::vector<unsigned> ticks((size_t)frames, 0);
            const double tStart = platform::nowMs();
            for (int f = 0; f < frames; ++f) {
                double s0 = platform::nowMs();
                game->stepTicks(1);
                sim[(size_t)f] = platform::nowMs() - s0;
                ticks[(size_t)f] = game->stats.tick;
                spin();
                double* slotGpu = &gpu[(size_t)f];
                cpu[(size_t)f] = renderer.benchFrame(*game, knobs, serialized, [slotGpu](double ms) { *slotGpu = ms; });
                if (passes == 0 && f == 0) { info = renderer.lastInfo; char b[20]; std::snprintf(b, sizeof b, "%016llx", (unsigned long long)game->stateHash()); hash = b; }
            }
            renderer.drain();
            if (renderer.failed()) { delete game; status.set("error vulkan " + renderer.error + " (run " + std::to_string(oi) + ")"); return 4; }
            wallTotal += platform::nowMs() - tStart;
            for (int f = 0; f < frames; ++f) {
                char b[128];
                std::snprintf(b, sizeof b, "%d,%d,%u,%.4f,%.3f,%.3f\n", passes, f, ticks[(size_t)f], sim[(size_t)f], cpu[(size_t)f], gpu[(size_t)f]);
                rows += b;
                if (std::isnan(gpu[(size_t)f])) invalidGpu += 1; else gpuAll.push_back(gpu[(size_t)f]);
            }
            cpuAll.insert(cpuAll.end(), cpu.begin(), cpu.end()); simAll.insert(simAll.end(), sim.begin(), sim.end());
            passes += 1;
            delete game;
        }
        const double wall = wallTotal / (double)(passes * frames);
        const std::string knobStr = knobs.summary();
        const std::string powerEnd = platform::powerState();
        const long stateBytes = methodIndex == 0 ? 0 : (long)info.dots * (long)sizeof(PPDotState);
        const long uploadBytes = (long)info.entities * (long)sizeof(PPEntity) + (methodIndex == 0 ? 0 : (long)info.entities * (long)sizeof(PPDotRange))
                               + (methodIndex == 1 ? (long)info.dots * (long)sizeof(PPDotState) : 0);
        double gpuMean = 0; for (double g : gpuAll) gpuMean += g; gpuMean = gpuAll.empty() ? NAN : gpuMean / (double)gpuAll.size();
        const double gpuMin = gpuAll.empty() ? NAN : *std::min_element(gpuAll.begin(), gpuAll.end());
        // per-frame file
        {
            std::ofstream o(dir + "/" + label + "_" + std::to_string(ri) + ".csv");
            o << "# ParticleParty bench " << label << " run " << ri << ", core " << PP_CORE_VERSION_STRING << ", utc " << platform::utcNow() << "\n";
            o << "# device " << platform::deviceModel() << ", gpu " << gpu << ", os " << platform::osVersion() << ", build " << platform::buildString() << ", method " << method << "\n";
            o << "# phase " << phase << " shape " << shapeName << " tier " << tier << " entities " << info.entities << " dotsPerEntity " << run.dotsPerEntity
              << " dots " << info.dots << " maxDots " << info.maxDots << " size " << width << "x" << height << " tick0 " << tick0 << " passes " << passes
              << " inflight " << inflight << " stateHash " << hash << "\n";
            o << "# knobs " << knobStr << "\n";
            o << "# method " << method << " threads " << info.threads << " stateSlots " << info.stateSlots << " stateBytes " << stateBytes << " uploadBytesPerFrame " << uploadBytes << "\n";
            o << "# power start " << powerStart << " | end " << powerEnd << "\n";
            o << "# vulkan " << renderer.apiVersion << " driver " << renderer.driverName << " " << renderer.driverInfo << " (" << renderer.driverVersion << ") timestampBits "
              << renderer.timestampBits << " periodNs " << renderer.timestampPeriodNs << " workgroup " << renderer.computeWorkgroup << " hostMemory " << renderer.hostMemory
              << " order " << oi << " cooldownMs " << cooldownMs << " invalidGpuFrames " << invalidGpu << "\n";
            o << "# fingerprint " << platform::buildFingerprint() << "\n";
            if (spinUs > 0) o << "# cpuSpinUs " << (int)spinUs << "\n";
            if (renderer.compressionMode == 1) o << "# compression off " << renderer.compressionReport << "\n";
            if (methodIndex == 1) { char cb[32]; std::snprintf(cb, sizeof cb, "0x%llx", renderer.takeCpusSeen());
                o << "# cpuHeap " << knobs.cpuHeap << " cpuPin " << knobs.cpuPin << " cpusSeen " << cb << "\n"; }
            o << "pass,frame,tick,simMs,cpuMs,gpuMs\n" << rows;
            o.close();
            if (!o) { status.set("error writing per-frame csv (run " + std::to_string(oi) + ")"); return 5; }   // CC-20261201-5 F6
        }
        // summary row
        std::vector<std::string> row = {
            platform::utcNow(), platform::deviceModel(), platform::osVersion(), platform::buildString(), PP_CORE_VERSION_STRING, gpu, method, label,
            std::to_string(ri), std::to_string(run.repeatIndex), phase, shapeName, std::to_string(tier), std::to_string(info.entities),
            std::to_string(run.dotsPerEntity), std::to_string(info.dots), std::to_string(info.maxDots), std::to_string((long)info.entities * info.maxDots),
            fmt("%.4g", run.dotSize), fmt("%.3g", run.res), std::to_string(width), std::to_string(height), run.bloom ? "1" : "0",
            std::to_string(tick0), std::to_string(frames), std::to_string(passes), std::to_string(inflight),
            fmt("%.4f", q(gpuAll, 0.5)), fmt("%.4f", q(gpuAll, 0.95)), fmt("%.4f", gpuMean), fmt("%.4f", gpuMin),
            fmt("%.4f", q(cpuAll, 0.5)), fmt("%.4f", q(cpuAll, 0.95)), fmt("%.4f", q(simAll, 0.5)), fmt("%.4f", wall), hash, knobStr,
            powerStart, powerEnd, std::to_string(info.threads), std::to_string(stateBytes), std::to_string(uploadBytes),
            renderer.apiVersion, renderer.driverName, renderer.driverInfo, renderer.driverVersion, std::to_string(renderer.vendorId), std::to_string(renderer.deviceId),
            std::to_string(renderer.timestampBits), fmt("%.4f", renderer.timestampPeriodNs), std::to_string(renderer.computeWorkgroup), renderer.hostMemory,
            platform::buildFingerprint(), std::to_string(oi), fmt("%.0f", cooldownMs), invalidGpu == 0 ? "1" : "0"};
        std::string line;
        for (size_t i = 0; i < row.size(); ++i) { if (i) line += ','; line += csvField(row[i]); }
        { std::ofstream so(summaryPath, std::ios::app); so << line << "\n"; so.close();
          if (!so) { status.set("error writing summary.csv (run " + std::to_string(oi) + ")"); return 5; } }   // CC-20261201-2 P2-9
        platform::log("run %3zu/%zu (#%d) %s E=%4d d=%4d dots=%7d size=%.3f res=%.2f bloom=%d  gpu p50 %.3f p95 %.3f ms  cpu %.3f  sim %.3f  wall %.3f ms/frame  (%d passes)  %s",
                      oi + 1, runs.size(), ri, method.c_str(), info.entities, run.dotsPerEntity, info.dots, run.dotSize, run.res, run.bloom ? 1 : 0,
                      q(gpuAll, 0.5), q(gpuAll, 0.95), q(cpuAll, 0.5), q(simAll, 0.5), wall, passes, powerEnd.c_str());
        status.set("running " + std::to_string(oi + 1) + "/" + std::to_string(runs.size()));
    }
    platform::log("summary: %s", summaryPath.c_str());
    renderer.drain();
    if (renderer.failed()) { status.set("error vulkan " + renderer.error); return 4; }
    if (validate) { platform::log("validation: %d errors, %d warnings", renderer.validationErrors(), renderer.validationWarnings());
                    std::ofstream(dir + "/validation.txt", std::ios::app) << "TOTAL errors " << renderer.validationErrors() << " warnings " << renderer.validationWarnings() << "\n"; }
    status.set("done " + std::to_string(runs.size()) + (validate ? " validation-errors " + std::to_string(renderer.validationErrors()) : ""));
    return 0;
}
