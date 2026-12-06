// dot_pool.h — slot allocator for the stateful baselines (port of DotPool.swift, same first-fit policy and growth).
#pragma once
#include <algorithm>
#include <cstdint>
#include <cstring>
#include <unordered_map>
#include <vector>
#include "pp/pp_render.h"

class DotPool {
public:
    explicit DotPool(int cap) : capacity(cap) { freeList.push_back({0, cap}); }
    int capacity;
    int highWater = 0;
    bool grew = false;

    void reset() { freeList.assign(1, {0, capacity}); owned.clear(); highWater = 0; }

    int update(const PPEntity* entities, int count, PPDotRange* ranges) {
        frame += 1;
        grew = false;
        int top = 0;
        for (int i = 0; i < count; ++i) {
            const PPEntity& e = entities[i];
            uint32_t bits; std::memcpy(&bits, &e.spawnTime, 4);
            uint64_t key = (uint64_t)e.seed << 32 | bits;
            int need = (int)e.dotCount;
            auto it = owned.find(key);
            bool have = it != owned.end();
            if (have && it->second.count != need) { release(it->second.first, it->second.count); owned.erase(it); have = false; }
            if (!have) {
                Slot s{allocate(need), need, nextGen, frame};
                nextGen += 1; if (nextGen == 0) nextGen = 1;
                it = owned.emplace(key, s).first;
            }
            it->second.frame = frame;
            const Slot& s = it->second;
            ranges[i].first = (unsigned)s.first; ranges[i].count = (unsigned)need; ranges[i].gen = s.gen; ranges[i].pad = 0;
            top = std::max(top, s.first + need);
        }
        if ((int)owned.size() > count) {
            for (auto it = owned.begin(); it != owned.end();) {
                if (it->second.frame != frame) { release(it->second.first, it->second.count); it = owned.erase(it); } else ++it;
            }
        }
        highWater = top;
        return top;
    }

private:
    struct Slot { int first, count; uint32_t gen; int frame; };
    struct Free { int first, count; };
    std::vector<Free> freeList;
    std::unordered_map<uint64_t, Slot> owned;
    uint32_t nextGen = 1;
    int frame = 0;

    int allocate(int n) {
        for (size_t i = 0; i < freeList.size(); ++i) {
            if (freeList[i].count < n) continue;
            int first = freeList[i].first;
            if (freeList[i].count == n) freeList.erase(freeList.begin() + (long)i); else { freeList[i].first += n; freeList[i].count -= n; }
            return first;
        }
        int old = capacity;
        capacity = std::max(capacity * 2, capacity + n);
        grew = true;
        if (!freeList.empty() && freeList.back().first + freeList.back().count == old) freeList.back().count += capacity - old;
        else freeList.push_back({old, capacity - old});
        return allocate(n);
    }

    void release(int first, int count) {
        size_t i = 0;
        while (i < freeList.size() && freeList[i].first < first) ++i;
        freeList.insert(freeList.begin() + (long)i, {first, count});
        if (i + 1 < freeList.size() && freeList[i].first + freeList[i].count == freeList[i + 1].first) {
            freeList[i].count += freeList[i + 1].count; freeList.erase(freeList.begin() + (long)i + 1);
        }
        if (i > 0 && freeList[i - 1].first + freeList[i - 1].count == freeList[i].first) {
            freeList[i - 1].count += freeList[i].count; freeList.erase(freeList.begin() + (long)i);
        }
    }
};
