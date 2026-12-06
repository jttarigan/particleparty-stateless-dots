import Foundation

/// Slot allocator for the stateful baselines (methods cpu and compute). Every live entity owns a contiguous range of
/// dot slots in the state pool, keyed by its identity (seed + spawn time); ranges are allocated first-fit when an entity
/// is first seen (or its dot count changes) and freed when it disappears. Each allocation gets a fresh generation
/// number, which the integrator compares with the slot's stored generation to detect a dot's first sight.
final class DotPool {
    private struct Slot { var first: Int; var count: Int; var gen: UInt32; var frame: Int }
    private(set) var capacity: Int
    private var free: [(first: Int, count: Int)]
    private var owned: [UInt64: Slot] = [:]
    private var nextGen: UInt32 = 1
    private var frame = 0
    /// Slots in use this frame (the highest allocated slot + 1).
    private(set) var highWater = 0
    /// Set when `update` had to grow the pool; the owner must enlarge its buffers to `capacity`.
    private(set) var grew = false

    init(capacity: Int) { self.capacity = capacity; free = [(0, capacity)] }

    func reset() {
        free = [(0, capacity)]
        owned.removeAll(keepingCapacity: true)
        highWater = 0
    }

    /// Maps this frame's entities to slots and writes one PPDotRange per entity (entity order). Returns the slot
    /// count in use.
    @discardableResult
    func update(entities: UnsafePointer<PPEntity>, count: Int, ranges: UnsafeMutablePointer<PPDotRange>) -> Int {
        frame += 1
        grew = false
        var top = 0
        for i in 0..<count {
            let e = entities[i]
            let key = UInt64(e.seed) << 32 | UInt64(e.spawnTime.bitPattern)
            let need = Int(e.dotCount)
            var slot = owned[key]
            if let s = slot, s.count != need { release(s.first, s.count); slot = nil }
            if slot == nil {
                let first = allocate(need)
                slot = Slot(first: first, count: need, gen: nextGen, frame: frame)
                nextGen &+= 1
                if nextGen == 0 { nextGen = 1 }
            }
            slot!.frame = frame
            owned[key] = slot
            ranges[i] = PPDotRange(first: UInt32(slot!.first), count: UInt32(need), gen: slot!.gen, pad: 0)
            top = max(top, slot!.first + need)
        }
        if owned.count > count {
            let gone = owned.filter { $0.value.frame != frame }
            for (k, s) in gone { release(s.first, s.count); owned[k] = nil }
        }
        highWater = top
        return top
    }

    private func allocate(_ n: Int) -> Int {
        for i in 0..<free.count where free[i].count >= n {
            let first = free[i].first
            if free[i].count == n { free.remove(at: i) } else { free[i].first += n; free[i].count -= n }
            return first
        }
        // no gap fits: grow at the end (doubling), merging with a trailing free block
        let old = capacity
        capacity = max(capacity * 2, capacity + n)
        grew = true
        if let last = free.last, last.first + last.count == old { free[free.count - 1].count += capacity - old }
        else { free.append((old, capacity - old)) }
        return allocate(n)
    }

    private func release(_ first: Int, _ count: Int) {
        var i = 0
        while i < free.count && free[i].first < first { i += 1 }
        free.insert((first, count), at: i)
        if i + 1 < free.count, free[i].first + free[i].count == free[i + 1].first {
            free[i].count += free[i + 1].count; free.remove(at: i + 1)
        }
        if i > 0, free[i - 1].first + free[i - 1].count == free[i].first {
            free[i - 1].count += free[i].count; free.remove(at: i)
        }
    }
}
