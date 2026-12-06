// main.cpp — NativeActivity entry. The work runs on its own thread (as on iOS, where Bench.run() runs off the main
// thread) while android_main keeps serving lifecycle and input events, so the activity never stalls. The screen is kept
// on for the whole launch. Launch:
//   adb shell am start -S -n com.josta.particleparty/android.app.NativeActivity -e args "--bench run1 --label x ..."
// The process exits when the work is done (DIR/status.txt says "done ..." or "error ...").
#include <android/native_activity.h>
#include <android/window.h>
#include <android_native_app_glue.h>
#include <atomic>
#include <cstdlib>
#include <thread>
#include "app.h"
#include "platform.h"

namespace {
std::atomic<bool>* g_running = nullptr;
// Lifecycle events while the work runs (CC-20261201-2 P2-4, CC-20261201-3 F5): a paused/stopped activity drops out of
// the top-app cpuset and GPU priority, so its timings are not comparable. The Mac driver greps logcat for
// "LIFECYCLE WARNING" and marks such a bench launch invalid; focus changes are logged as notes only.
void onAppCmd(android_app*, int32_t cmd) {
    if (!g_running || !g_running->load()) return;
    const char* name = nullptr; bool warn = false;
    switch (cmd) {
        case APP_CMD_PAUSE: name = "PAUSE"; warn = true; break;
        case APP_CMD_STOP: name = "STOP"; warn = true; break;
        case APP_CMD_TERM_WINDOW: name = "TERM_WINDOW"; warn = true; break;
        case APP_CMD_LOST_FOCUS: name = "LOST_FOCUS"; break;
        case APP_CMD_GAINED_FOCUS: name = "GAINED_FOCUS"; break;
        case APP_CMD_RESUME: name = "RESUME"; break;
        case APP_CMD_CONFIG_CHANGED: name = "CONFIG_CHANGED"; break;
        default: break;
    }
    if (name) platform::log("%s %s during the run at %.0f ms", warn ? "LIFECYCLE WARNING:" : "lifecycle:", name, platform::nowMs());
}
}  // namespace

void android_main(android_app* app) {
    platform::init(app->activity);
    ANativeActivity_setWindowFlags(app->activity, AWINDOW_FLAG_KEEP_SCREEN_ON, 0);
    Args args;
    args.a = platform::launchArguments();
    std::string joined;
    for (auto& s : args.a) joined += s + " ";
    platform::log("launch args: %s", joined.c_str());
    platform::log("device %s | %s | build %s", platform::deviceModel().c_str(), platform::osVersion().c_str(), platform::buildString().c_str());

    std::atomic<bool> finished{false};
    std::atomic<int> code{0};
    std::atomic<bool> running{true};
    g_running = &running;
    app->onAppCmd = onAppCmd;
    std::thread worker([&] {
        platform::attachThread();
        int rc = 0;
        if (args.has("--bench")) rc = runBench(args);
        else if (args.has("--capture")) rc = runCapture(args);
        else platform::log("nothing to do: pass -e args \"--bench DIR ...\" or \"--capture out.png ...\"");
        code = rc;
        running = false;
        platform::detachThread();
        finished = true;
    });

    bool finishing = false;
    while (true) {
        int events; android_poll_source* src;
        // after finish() wait for the destroy event instead of spinning (CC-20261201-2 P2-4)
        while (ALooper_pollOnce((finished && !finishing) ? 0 : 100, nullptr, &events, (void**)&src) >= 0) {
            if (src) src->process(app, src);
            if (app->destroyRequested) break;
        }
        if (finished && !finishing) {
            worker.join();
            platform::log("exit %d", code.load());
            finishing = true;
            ANativeActivity_finish(app->activity);
        }
        if (app->destroyRequested) break;
    }
    if (!finishing) { worker.join(); }   // destroyed while running: let the worker end its run cleanly
    std::exit(code.load());
}
