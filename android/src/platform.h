// platform.h — Android counterparts of FrameLog.swift's Platform enum (device, OS, build, power state) plus the
// app's folders, logging and the launch arguments.
#pragma once
#include <string>
#include <vector>

struct ANativeActivity;

namespace platform {
void init(ANativeActivity* activity);          // call once on the thread that will query power state (attaches JNI)
void attachThread();                           // any other thread that calls powerState()
void detachThread();
std::vector<std::string> launchArguments();     // the intent's "args" extra, split on spaces ("--bench x --label y")
std::string filesDir();                         // the app's external files dir (adb pull-able): .../Android/data/<pkg>/files
std::string deviceModel();                      // "Xiaomi 23122PCD1G (POCO X6 Pro; soc MT6897)"
std::string osVersion();                        // "Android 16 (API 36) <build id>"
std::string buildFingerprint();
std::string buildString();                      // the app's build stamp (git hash + date, from build.sh)
// "thermal=none battery=0.73 unplugged lowPower=0 headroom=0.12 tempC=31.5" (thermal: Android's AThermal status names)
std::string powerState();
void log(const char* fmt, ...);                 // logcat (tag ParticleParty) and stdout
double nowMs();                                 // CLOCK_MONOTONIC
std::string utcNow();                           // ISO 8601, like Swift's ISO8601DateFormatter
}  // namespace platform
