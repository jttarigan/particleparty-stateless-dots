// vk_renderer.h — Vulkan renderer, a port of apple/ParticleParty/Sources/Renderer.swift (same passes, same buffers,
// same three dot methods). GPU time = timestamps at the top and bottom of each frame's command buffer (the counterpart
// of Metal's gpuStartTime/gpuEndTime); frames without a usable timestamp report NaN, never a CPU-fence time.
#pragma once
#include <atomic>
#include <vulkan/vulkan.h>
#include <cstdint>
#include <functional>
#include <string>
#include <vector>
#include "dot_pool.h"
#include "game.h"
#include "knobs.h"
#include "worker_pool.h"

struct PPPostParams { float texelX, texelY, strength, exposure, dirX, dirY, vignette, pad0; };   // ShaderTypes.h

class VkRenderer {
public:
    static constexpr int maxEntities = 1024;
    static constexpr int slots = 3;   // frames in flight (Metal: DispatchSemaphore(3))

    struct FrameInfo { int entities = 0, dots = 0, maxDots = 0; double cpuMs = 0; int method = 0, stateSlots = 0, threads = 0; };
    FrameInfo lastInfo;
    unsigned long long takeCpusSeen() { return cpusSeen.exchange(0); }
    double lastGpuMs = 0;

    // identity for the logs
    std::string gpuName, driverName, driverInfo, apiVersion, driverVersion, hostMemory, deviceMemory;
    uint32_t vendorId = 0, deviceId = 0;
    int timestampBits = 0; double timestampPeriodNs = 0; int computeWorkgroup = 0;

    // validate: enable VK_LAYER_KHRONOS_validation (bundled in the validation APK) and log every message to
    // logcat and to validationLog (a file); never for timing runs.
    bool init(std::string* err, bool validate = false, const std::string& validationLog = "");
    // Diagnostic options for the eval 3 repro (x6p tile corruption 11-28); set them BEFORE init(). Defaults leave
    // init() and every image exactly as before (no extra extension, feature or pNext).
    //   syncValidation   with validate: also enable the validation layer's synchronization validation
    //   compressionMode  -1 untouched; 0 enable VK_EXT_image_compression_control and only report each target's
    //                    compression (driver default); 1 the same with compression DISABLED on every render target.
    //                    0/1 make init() fail when the device lacks the extension or its feature.
    bool syncValidation = false;
    int compressionMode = -1;
    std::string compressionReport;   // one "name WxH fmt flags=0x.. fixed=0x.." entry per created target (mode 0/1)
    int validationErrors() const;
    int validationWarnings() const;
    ~VkRenderer();

    // A render target for offscreen frames (bench: never read back; capture: copied to host memory).
    bool makeOffscreenTarget(int w, int h);
    int targetWidth() const { return out.w; }
    int targetHeight() const { return out.h; }

    // Encodes and submits one frame into the offscreen target. serialized: waits for the GPU and returns its time in
    // *gpuMs (also passed to onGpu). Pipelined: onGpu runs when the frame's slot is reused or in drain().
    double benchFrame(Game& game, const Knobs& knobs, bool serialized, std::function<void(double)> onGpu, double* gpuMs = nullptr);
    void drain();
    // Renders one frame into a w x h sRGB RGBA8 image and returns the bytes (row-major, 4 bytes per pixel).
    bool capture(Game& game, const Knobs& knobs, int w, int h, std::vector<uint8_t>* rgba);
    // Sticky error: the first failed Vulkan call (submit, fence wait, end of a command buffer, target or state buffer
    // allocation). Once set, no further frame is submitted; callers must stop and report "error vulkan ...".
    std::string error;
    bool failed() const { return !error.empty(); }

private:
    struct Buffer { VkBuffer buf = VK_NULL_HANDLE; VkDeviceMemory mem = VK_NULL_HANDLE; void* map = nullptr; VkDeviceSize size = 0; bool coherent = true; };
    struct Image { VkImage img = VK_NULL_HANDLE; VkDeviceMemory mem = VK_NULL_HANDLE; VkImageView view = VK_NULL_HANDLE; VkFramebuffer fb = VK_NULL_HANDLE; int w = 0, h = 0; };
    struct Slot {
        VkCommandBuffer cb = VK_NULL_HANDLE; VkFence fence = VK_NULL_HANDLE; VkQueryPool queries = VK_NULL_HANDLE;
        Buffer entities, ranges, params; VkDescriptorSet set = VK_NULL_HANDLE;
        bool pending = false; std::function<void(double)> onGpu;
    };

    VkDebugUtilsMessengerEXT messenger = VK_NULL_HANDLE;
    VkInstance instance = VK_NULL_HANDLE; VkPhysicalDevice phys = VK_NULL_HANDLE; VkDevice dev = VK_NULL_HANDLE;
    VkQueue queue = VK_NULL_HANDLE; uint32_t family = 0; VkCommandPool cmdPool = VK_NULL_HANDLE;
    VkPhysicalDeviceMemoryProperties memProps{};
    uint64_t timestampMask = 0;
    VkDeviceSize atom = 1;   // nonCoherentAtomSize
    void fail(const char* what, VkResult r);
    VkRenderPass rpDots = VK_NULL_HANDLE, rpPost = VK_NULL_HANDLE, rpOut = VK_NULL_HANDLE;
    VkDescriptorSetLayout dotsLayout = VK_NULL_HANDLE, postLayout = VK_NULL_HANDLE;
    VkPipelineLayout dotsPL = VK_NULL_HANDLE, postPL = VK_NULL_HANDLE;
    VkPipeline dotPipe = VK_NULL_HANDLE, dotStatePipe = VK_NULL_HANDLE, integratePipe = VK_NULL_HANDLE;
    VkPipeline downPipe = VK_NULL_HANDLE, blurPipe = VK_NULL_HANDLE, compositePipe = VK_NULL_HANDLE;
    VkDescriptorPool descPool = VK_NULL_HANDLE; VkSampler sampler = VK_NULL_HANDLE;
    std::vector<VkShaderModule> modules;

    Buffer primBuf, shapeBuf, vertBuf, dummyBuf;
    const PPPrimitive* primsPtr = nullptr; const PPShapeDesc* shapesPtr = nullptr; const PPVertex* vertsPtr = nullptr;
    Slot slot[slots];
    int frameIndex = 0;

    // stateful baselines
    DotPool pool{16384};
    uint64_t poolOwner = 0; int poolGeneration = -1, poolMethod = -1;
    bool haveLastRenderTime = false; float lastRenderTime = 0;
    std::vector<Buffer> cpuState; int cpuCursor = 0, cpuCapacity = 0;
    std::vector<PPDotState> heapState[2]; int heapCur = 0; bool heapValid = false;   // knobs.cpuHeap (R2-06 check)
    std::vector<PPEntity> heapEnts; std::vector<PPDotRange> heapRanges;              // knobs.cpuHeap 2
    int pinnedCpu = -1;                                                              // knobs.cpuPin in force (-1 none)
    std::atomic<unsigned long long> cpusSeen{0};                                     // CPUs that ran the integration
    Buffer gpuState; int gpuCapacity = 0;
    WorkerPool workers;

    // targets
    Image hdr, half, qa, qb, out, cap;
    int targetW = 0, targetH = 0;
    VkDescriptorSet setDown1 = VK_NULL_HANDLE, setDown2 = VK_NULL_HANDLE, setBlurH = VK_NULL_HANDLE, setBlurV = VK_NULL_HANDLE;
    VkDescriptorSet setComp = VK_NULL_HANDLE, setCompNoBloom = VK_NULL_HANDLE;
    Buffer readback;

    uint32_t findMemory(uint32_t bits, VkMemoryPropertyFlags need, VkMemoryPropertyFlags want, VkMemoryPropertyFlags* got);
    bool makeBuffer(Buffer& b, VkDeviceSize size, VkBufferUsageFlags usage, bool host, bool cachedForCpuReads = false);
    void destroyBuffer(Buffer& b);
    void flush(Buffer& b, VkDeviceSize size);
    bool makeImage(Image& im, int w, int h, VkFormat fmt, VkImageUsageFlags usage, VkRenderPass rp, const char* name = "");
    PFN_vkGetImageSubresourceLayout2EXT getLayout2 = nullptr;   // compressionMode >= 0 only
    void destroyImage(Image& im);
    bool makeTargets(int w, int h);
    void writePostSet(VkDescriptorSet s, VkImageView a, VkImageView b, VkImageView c);
    VkShaderModule module(const uint32_t* code, size_t bytes);
    VkPipeline graphicsPipeline(VkShaderModule vs, VkShaderModule fs, VkPipelineLayout layout, VkRenderPass rp, bool additive);
    bool ensureStateCapacity(int method);
    int integrateOnCPU(const PPEntity* ents, int count, const PPDotRange* ranges, const PPDotState* prev, PPDotState* next,
                       const PPFrameParams* params, int threads);
    void waitSlot(Slot& s);
    void encode(Slot& s, Game& game, const Knobs& knobs, Image& output);
};
