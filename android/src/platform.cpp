// platform.cpp — see platform.h. Battery state comes from the sticky ACTION_BATTERY_CHANGED intent and power-save mode
// from PowerManager (JNI); thermal status and headroom from the NDK (AThermal, API 30/31).
#include "platform.h"
#include <android/log.h>
#include <android/native_activity.h>
#include <android/thermal.h>
#include <jni.h>
#include <sys/system_properties.h>
#include <cmath>
#include <cstdarg>
#include <cstdio>
#include <ctime>
#include <sstream>

#ifndef PP_BUILD_STRING
#define PP_BUILD_STRING "dev"
#endif

namespace platform {
namespace {
ANativeActivity* g_activity = nullptr;
AThermalManager* g_thermal = nullptr;

std::string prop(const char* name) {
    char v[PROP_VALUE_MAX] = {0};
    __system_property_get(name, v);
    return v;
}
JNIEnv* env() {
    JNIEnv* e = nullptr;
    if (!g_activity) return nullptr;
    if (g_activity->vm->GetEnv((void**)&e, JNI_VERSION_1_6) != JNI_OK) g_activity->vm->AttachCurrentThread(&e, nullptr);
    return e;
}
void clearExc(JNIEnv* e) { if (e->ExceptionCheck()) e->ExceptionClear(); }
}  // namespace

void init(ANativeActivity* activity) {
    g_activity = activity;
    env();
    if (__builtin_available(android 30, *)) g_thermal = AThermal_acquireManager();
}
void attachThread() { env(); }
void detachThread() { if (g_activity) g_activity->vm->DetachCurrentThread(); }

std::vector<std::string> launchArguments() {
    std::vector<std::string> out;
    JNIEnv* e = env();
    if (!e) return out;
    jobject act = g_activity->clazz;
    jclass ac = e->GetObjectClass(act);
    jmethodID getIntent = e->GetMethodID(ac, "getIntent", "()Landroid/content/Intent;");
    jobject intent = e->CallObjectMethod(act, getIntent);
    clearExc(e);
    if (!intent) return out;
    jclass ic = e->GetObjectClass(intent);
    jmethodID getExtra = e->GetMethodID(ic, "getStringExtra", "(Ljava/lang/String;)Ljava/lang/String;");
    jstring key = e->NewStringUTF("args");
    jstring val = (jstring)e->CallObjectMethod(intent, getExtra, key);
    clearExc(e);
    if (val) {
        const char* s = e->GetStringUTFChars(val, nullptr);
        std::istringstream ss(s);
        std::string tok;
        while (ss >> tok) out.push_back(tok);
        e->ReleaseStringUTFChars(val, s);
    }
    return out;
}

std::string filesDir() { return g_activity && g_activity->externalDataPath ? g_activity->externalDataPath : "/data/local/tmp"; }

std::string deviceModel() {
    std::string s = prop("ro.product.manufacturer") + " " + prop("ro.product.model");
    std::string name = prop("ro.product.marketname");
    if (name.empty()) name = prop("ro.product.vendor.marketname");
    std::string soc = prop("ro.soc.model");
    if (!name.empty() || !soc.empty()) s += " (" + (name.empty() ? std::string() : name + "; ") + "soc " + soc + ")";
    return s;
}
std::string osVersion() { return "Android " + prop("ro.build.version.release") + " (API " + prop("ro.build.version.sdk") + ") " + prop("ro.build.display.id"); }
std::string buildFingerprint() { return prop("ro.build.fingerprint"); }
std::string buildString() { return PP_BUILD_STRING; }

std::string powerState() {
    std::string th = "unknown";
    float headroom = NAN;
    if (__builtin_available(android 30, *)) {
        if (g_thermal) {
            static const char* names[] = {"none", "light", "moderate", "severe", "critical", "emergency", "shutdown"};
            int st = (int)AThermal_getCurrentThermalStatus(g_thermal);
            th = st >= 0 && st <= 6 ? names[st] : "error";
        }
    }
    if (__builtin_available(android 31, *)) { if (g_thermal) headroom = AThermal_getThermalHeadroom(g_thermal, 0); }
    float level = NAN, tempC = NAN;
    std::string status = "unknown";
    int lowPower = -1;
    JNIEnv* e = env();
    if (e && e->PushLocalFrame(32) == 0) {   // the worker thread never returns to Java: free this call's local refs
        jobject act = g_activity->clazz;
        jclass ifc = e->FindClass("android/content/IntentFilter");
        jobject filter = e->NewObject(ifc, e->GetMethodID(ifc, "<init>", "(Ljava/lang/String;)V"), e->NewStringUTF("android.intent.action.BATTERY_CHANGED"));
        jclass ctx = e->FindClass("android/content/Context");
        jmethodID reg = e->GetMethodID(ctx, "registerReceiver", "(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;)Landroid/content/Intent;");
        jobject intent = e->CallObjectMethod(act, reg, nullptr, filter);
        clearExc(e);
        if (intent) {
            jclass ic = e->GetObjectClass(intent);
            jmethodID gi = e->GetMethodID(ic, "getIntExtra", "(Ljava/lang/String;I)I");
            auto geti = [&](const char* k) { jstring js = e->NewStringUTF(k); int v = e->CallIntMethod(intent, gi, js, -1); e->DeleteLocalRef(js); clearExc(e); return v; };
            int lv = geti("level"), sc = geti("scale"), st = geti("status"), plugged = geti("plugged"), temp = geti("temperature");
            if (lv >= 0 && sc > 0) level = (float)lv / (float)sc;
            if (temp > -1000) tempC = (float)temp / 10.0f;
            // BatteryManager.BATTERY_STATUS_*: 2 charging, 3 discharging, 4 not charging, 5 full; the Apple log says "unplugged"
            status = st == 2 ? "charging" : (st == 5 ? "full" : (plugged > 0 ? "plugged-notcharging" : "unplugged"));
        }
        jmethodID gss = e->GetMethodID(ctx, "getSystemService", "(Ljava/lang/String;)Ljava/lang/Object;");
        jobject pm = e->CallObjectMethod(act, gss, e->NewStringUTF("power"));
        clearExc(e);
        if (pm) {
            jclass pmc = e->GetObjectClass(pm);
            jmethodID ps = e->GetMethodID(pmc, "isPowerSaveMode", "()Z");
            lowPower = e->CallBooleanMethod(pm, ps) ? 1 : 0;
            clearExc(e);
        }
        e->PopLocalFrame(nullptr);
    }
    char b[200];
    std::snprintf(b, sizeof b, "thermal=%s battery=%.2f %s lowPower=%d headroom=%.3f tempC=%.1f", th.c_str(), level, status.c_str(), lowPower, headroom, tempC);
    return b;
}

void log(const char* fmt, ...) {
    va_list a, b;
    va_start(a, fmt); va_copy(b, a);
    __android_log_vprint(ANDROID_LOG_INFO, "ParticleParty", fmt, a);
    std::vprintf(fmt, b); std::printf("\n"); std::fflush(stdout);
    va_end(b); va_end(a);
}

double nowMs() { timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec * 1e3 + t.tv_nsec / 1e6; }

std::string utcNow() {
    time_t t = time(nullptr); tm g; gmtime_r(&t, &g);
    char b[32]; strftime(b, sizeof b, "%Y-%m-%dT%H:%M:%SZ", &g);
    return b;
}
}  // namespace platform
