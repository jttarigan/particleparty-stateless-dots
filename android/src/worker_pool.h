// worker_pool.h — persistent threads for the CPU baseline's integration (the counterpart of
// DispatchQueue.concurrentPerform on Apple): run(n, fn) calls fn(0..n-1) with the caller taking index 0.
#pragma once
#include <atomic>
#include <condition_variable>
#include <functional>
#include <mutex>
#include <thread>
#include <vector>

class WorkerPool {
public:
    ~WorkerPool() { stop(); }

    void run(int n, const std::function<void(int)>& fn) {
        if (n <= 1) { fn(0); return; }
        ensure(n - 1);
        {
            std::lock_guard<std::mutex> l(m);
            job = &fn; active = n - 1; remaining = n - 1; ++generation;
        }
        cv.notify_all();
        fn(0);
        std::unique_lock<std::mutex> l(m);
        done.wait(l, [&] { return remaining == 0; });
        job = nullptr;
    }

private:
    std::vector<std::thread> threads;
    std::mutex m; std::condition_variable cv, done;
    const std::function<void(int)>* job = nullptr;
    int active = 0, remaining = 0; unsigned generation = 0; bool quit = false;

    void ensure(int count) {
        while ((int)threads.size() < count) {
            int idx = (int)threads.size() + 1;
            threads.emplace_back([this, idx] {
                unsigned seen = 0;
                for (;;) {
                    const std::function<void(int)>* f;
                    {
                        std::unique_lock<std::mutex> l(m);
                        cv.wait(l, [&] { return quit || generation != seen; });
                        if (quit) return;
                        seen = generation;
                        if (idx > active) continue;
                        f = job;
                    }
                    (*f)(idx);
                    std::lock_guard<std::mutex> l(m);
                    if (--remaining == 0) done.notify_one();
                }
            });
        }
    }
    void stop() {
        { std::lock_guard<std::mutex> l(m); quit = true; }
        cv.notify_all();
        for (auto& t : threads) t.join();
        threads.clear();
    }
};
