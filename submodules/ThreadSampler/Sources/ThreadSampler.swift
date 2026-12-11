import Foundation
import Darwin
import MachO

/// In-process sampling profiler for the debug menu.
///
/// Every tick each thread's accumulated CPU time is read; threads the kernel reports as
/// running are suspended just long enough to read their registers and follow the
/// frame-pointer chain. While a thread is suspended nothing allocates and no lock is
/// taken: if the suspended thread holds the allocator lock, one malloc here deadlocks.
///
/// Replaces the stock CpuProfiler (ObjC++), old: submodules/CpuProfiler@c8ddfcb695 (telenok-main).
public enum ThreadSampler {
    private static let stateLock = NSLock()
    private static var running = false

    public static var isRunning: Bool {
        stateLock.lock()
        defer { stateLock.unlock() }
        return running
    }

    /// Samples all threads for `duration` seconds at `rate` samples per second and returns
    /// a text report: per-thread CPU shares, a merged call tree per thread and a Binary
    /// Images footer for offline symbolication. `completion` runs on the main queue; while
    /// another profile is running it gets nil right away.
    public static func collect(duration: TimeInterval, rate: Double, completion: @escaping (String?) -> Void) {
        stateLock.lock()
        let alreadyRunning = running
        running = true
        stateLock.unlock()
        if alreadyRunning {
            DispatchQueue.main.async {
                completion(nil)
            }
            return
        }

        // User-interactive: the sampler must not be the thread that gets descheduled when
        // the device is busy, which is exactly when a profile is taken.
        DispatchQueue(label: "me.telenok.thread-sampler", qos: .userInteractive).async {
            let report = SamplerRun(duration: duration, rate: rate).run()
            ThreadSampler.stateLock.lock()
            ThreadSampler.running = false
            ThreadSampler.stateLock.unlock()
            DispatchQueue.main.async {
                completion(report)
            }
        }
    }
}

// Deep enough for media pipelines (~20 frames) without making a sample expensive.
private let maxFrames = 48

private let threadBasicInfoFlavor: thread_flavor_t = 3 // THREAD_BASIC_INFO
private let threadIdentifierInfoFlavor: thread_flavor_t = 4 // THREAD_IDENTIFIER_INFO
private let idleThreadFlag: Int32 = 0x2 // TH_FLAGS_IDLE
private let runningThreadState: Int32 = 1 // TH_STATE_RUNNING
private let uuidLoadCommand: UInt32 = 0x1b // LC_UUID

private func infoCount<T>(_ type: T.Type) -> mach_msg_type_number_t {
    return mach_msg_type_number_t(MemoryLayout<T>.size / MemoryLayout<natural_t>.size)
}

/// Return addresses pushed by arm64e system code carry signature bits; user-space
/// addresses fit in 40 bits.
@inline(__always)
private func strippedPointer(_ value: UInt) -> UInt {
    return value & 0x0000_00ff_ffff_ffff
}

#if arch(arm64)
private let armThreadState64Flavor: thread_state_flavor_t = 6 // ARM_THREAD_STATE64

/// Reads one thread's stack into `frames`. `thread` must be suspended by the caller,
/// which resumes it before anything that allocates.
private func walkStack(_ thread: thread_t, stackLow: UInt, stackHigh: UInt, frames: UnsafeMutablePointer<UInt>) -> Int {
    var state = arm_thread_state64_t()
    var stateCount = infoCount(arm_thread_state64_t.self)
    let status = withUnsafeMutablePointer(to: &state) { statePointer in
        statePointer.withMemoryRebound(to: natural_t.self, capacity: Int(stateCount)) { rawState in
            thread_get_state(thread, armThreadState64Flavor, rawState, &stateCount)
        }
    }
    if status != KERN_SUCCESS {
        return 0
    }

    var count = 0
    let pc = UInt(state.__pc)
    let lr = strippedPointer(UInt(state.__lr))
    var framePointer = UInt(state.__fp)

    if pc != 0 {
        frames[count] = pc
        count += 1
    }
    // The leaf's caller lives only in lr until the prologue has pushed it.
    if lr != 0 && lr != pc {
        frames[count] = lr
        count += 1
    }

    let wordSize = UInt(MemoryLayout<UInt>.size)
    while count < maxFrames {
        if framePointer < stackLow || framePointer + 2 * wordSize > stackHigh {
            break
        }
        if framePointer & 0x7 != 0 {
            break
        }
        guard let record = UnsafePointer<UInt>(bitPattern: framePointer) else {
            break
        }
        let nextFramePointer = record[0]
        let returnAddress = strippedPointer(record[1])
        if returnAddress == 0 {
            break
        }
        frames[count] = returnAddress
        count += 1
        // The chain grows towards the stack base; anything else is a corrupt or
        // half-written frame record.
        if nextFramePointer <= framePointer {
            break
        }
        framePointer = nextFramePointer
    }
    return count
}
#endif

/// Samples that differ only in the leaf stay together in a merged call tree, which is
/// what keeps the report readable.
private final class CallNode {
    var count = 0
    var children: [UInt: CallNode] = [:]
}

private final class ThreadTrack {
    let threadId: UInt64
    var name = ""
    var firstCpuMicroseconds: UInt64 = 0
    var lastCpuMicroseconds: UInt64 = 0
    var hasFirstCpu = false
    var sampleCount = 0
    let root = CallNode()

    init(threadId: UInt64) {
        self.threadId = threadId
    }

    var cpuMicroseconds: UInt64 {
        return self.lastCpuMicroseconds - self.firstCpuMicroseconds
    }
}

private final class SamplerRun {
    private let duration: Double
    private let rate: Double
    private var tracks: [UInt64: ThreadTrack] = [:]
    private var totalSamples = 0
    private var suspendFailures = 0
    private var imageBases = Set<UInt>()

    init(duration: Double, rate: Double) {
        self.duration = duration
        self.rate = rate
    }

    func run() -> String {
        let interval = 1.0 / max(1.0, self.rate)

        var timebase = mach_timebase_info_data_t()
        mach_timebase_info(&timebase)
        let toNanoseconds = { (ticks: UInt64) -> UInt64 in ticks * UInt64(timebase.numer) / UInt64(timebase.denom) }

        let start = mach_absolute_time()
        let end = start + UInt64(self.duration * 1.0e9 * Double(timebase.denom) / Double(timebase.numer))
        let samplerThread = mach_thread_self()

        let frames = UnsafeMutablePointer<UInt>.allocate(capacity: maxFrames)
        defer { frames.deallocate() }

        while mach_absolute_time() < end {
            let tickStart = mach_absolute_time()
            self.tick(samplerThread: samplerThread, frames: frames)
            let elapsed = Double(toNanoseconds(mach_absolute_time() - tickStart)) / 1.0e9
            let remaining = interval - elapsed
            if remaining > 0.0 {
                usleep(useconds_t(remaining * 1.0e6))
            }
        }

        mach_port_deallocate(mach_task_self_, samplerThread)
        let wallSeconds = Double(toNanoseconds(mach_absolute_time() - start)) / 1.0e9
        return self.report(wallSeconds: wallSeconds)
    }

    private func tick(samplerThread: thread_t, frames: UnsafeMutablePointer<UInt>) {
        var threadList: thread_act_array_t?
        var threadCount: mach_msg_type_number_t = 0
        guard task_threads(mach_task_self_, &threadList, &threadCount) == KERN_SUCCESS, let threads = threadList else {
            return
        }
        defer {
            for i in 0 ..< Int(threadCount) {
                mach_port_deallocate(mach_task_self_, threads[i])
            }
            vm_deallocate(mach_task_self_, vm_address_t(UInt(bitPattern: threads)), vm_size_t(Int(threadCount) * MemoryLayout<thread_t>.stride))
        }

        for i in 0 ..< Int(threadCount) {
            let thread = threads[i]
            if thread == samplerThread {
                continue
            }

            var identifierInfo = thread_identifier_info()
            var identifierCount = infoCount(thread_identifier_info.self)
            let identifierStatus = withUnsafeMutablePointer(to: &identifierInfo) { pointer in
                pointer.withMemoryRebound(to: integer_t.self, capacity: Int(identifierCount)) {
                    thread_info(thread, threadIdentifierInfoFlavor, $0, &identifierCount)
                }
            }
            if identifierStatus != KERN_SUCCESS {
                continue
            }

            var basicInfo = thread_basic_info()
            var basicCount = infoCount(thread_basic_info.self)
            let basicStatus = withUnsafeMutablePointer(to: &basicInfo) { pointer in
                pointer.withMemoryRebound(to: integer_t.self, capacity: Int(basicCount)) {
                    thread_info(thread, threadBasicInfoFlavor, $0, &basicCount)
                }
            }
            if basicStatus != KERN_SUCCESS {
                continue
            }
            if basicInfo.flags & idleThreadFlag != 0 {
                continue
            }

            let cpuMicroseconds =
                UInt64(basicInfo.user_time.seconds) * 1_000_000 + UInt64(basicInfo.user_time.microseconds) +
                UInt64(basicInfo.system_time.seconds) * 1_000_000 + UInt64(basicInfo.system_time.microseconds)

            let track: ThreadTrack
            if let existing = self.tracks[identifierInfo.thread_id] {
                track = existing
            } else {
                track = ThreadTrack(threadId: identifierInfo.thread_id)
                self.tracks[identifierInfo.thread_id] = track
            }
            if !track.hasFirstCpu {
                track.hasFirstCpu = true
                track.firstCpuMicroseconds = cpuMicroseconds
            }
            track.lastCpuMicroseconds = cpuMicroseconds

            // Only on-CPU threads get a stack: this is a CPU profile, and it keeps the
            // suspensions per tick to a handful.
            if basicInfo.run_state != runningThreadState {
                continue
            }

            // Name and stack bounds are read before suspending on purpose:
            // pthread_from_mach_thread_np walks the pthread list under a lock, and taking
            // that lock while its owner is suspended deadlocks.
            guard let handle = pthread_from_mach_thread_np(thread) else {
                continue
            }
            if track.name.isEmpty {
                var nameBuffer = [CChar](repeating: 0, count: 64)
                if pthread_getname_np(handle, &nameBuffer, nameBuffer.count) == 0 && nameBuffer[0] != 0 {
                    track.name = String(cString: nameBuffer)
                }
            }
            let stackHigh = UInt(bitPattern: pthread_get_stackaddr_np(handle))
            let stackLow = stackHigh - UInt(pthread_get_stacksize_np(handle))

            #if arch(arm64)
            if thread_suspend(thread) != KERN_SUCCESS {
                self.suspendFailures += 1
                continue
            }
            let frameCount = walkStack(thread, stackLow: stackLow, stackHigh: stackHigh, frames: frames)
            thread_resume(thread)

            // Everything below allocates, so it must not run while the thread is suspended.
            if frameCount > 0 {
                track.sampleCount += 1
                self.totalSamples += 1
                track.root.count += 1
                var node = track.root
                for frameIndex in stride(from: frameCount - 1, through: 0, by: -1) {
                    let address = frames[frameIndex]
                    let child: CallNode
                    if let existing = node.children[address] {
                        child = existing
                    } else {
                        child = CallNode()
                        node.children[address] = child
                    }
                    child.count += 1
                    node = child
                }
            }
            #else
            _ = stackLow
            _ = stackHigh
            #endif
        }
    }

    private func describe(_ address: UInt) -> String {
        var info = Dl_info()
        if let pointer = UnsafeRawPointer(bitPattern: address), dladdr(pointer, &info) != 0, let fileName = info.dli_fname {
            let base = UInt(bitPattern: info.dli_fbase)
            self.imageBases.insert(base)
            let imageName = (String(cString: fileName) as NSString).lastPathComponent
            let imageOffset = address - base
            if let symbolName = info.dli_sname, info.dli_saddr != nil {
                let symbolOffset = address - UInt(bitPattern: info.dli_saddr)
                return String(format: "%@+0x%lx  (%s+0x%lx)", imageName, imageOffset, symbolName, symbolOffset)
            }
            return String(format: "%@+0x%lx", imageName, imageOffset)
        }
        return String(format: "0x%lx", address)
    }

    private func appendTree(_ output: inout String, node: CallNode, depth: Int, threshold: Int) {
        if depth > 40 {
            return
        }
        let children = node.children.sorted { lhs, rhs in
            if lhs.value.count != rhs.value.count {
                return lhs.value.count > rhs.value.count
            }
            return lhs.key < rhs.key
        }
        for (address, child) in children {
            if child.count < threshold {
                continue
            }
            output += String(format: "  %5ld  ", child.count)
            output += String(repeating: " ", count: depth * 2)
            output += self.describe(address)
            output += "\n"
            self.appendTree(&output, node: child, depth: depth + 1, threshold: threshold)
        }
    }

    private func report(wallSeconds: Double) -> String {
        let sorted = self.tracks.values.sorted { $0.cpuMicroseconds > $1.cpuMicroseconds }
        let cpuPercent = { (track: ThreadTrack) -> Double in Double(track.cpuMicroseconds) / 1.0e6 / wallSeconds * 100.0 }
        let totalCpuPercent = sorted.reduce(0.0) { $0 + cpuPercent($1) }

        var output = ""
        output += String(format: "CPU profile: %.2fs wall, %ld samples at %.0f Hz, %ld threads, %.1f%% of one core total\n", wallSeconds, self.totalSamples, self.rate, self.tracks.count, totalCpuPercent)

        let processInfo = ProcessInfo.processInfo
        let thermalNames = ["nominal", "fair", "serious", "critical"]
        let thermalName = thermalNames[min(3, max(0, processInfo.thermalState.rawValue))]
        output += "Thermal state: \(thermalName)\(tlkLit("6glqhkr54gy4ijy4vcinxvjqcrovq"))\(processInfo.isLowPowerModeEnabled ? "yes" : "no"), processors: \(processInfo.activeProcessorCount) active of \(processInfo.processorCount)\n\n"

        if self.suspendFailures > 0 {
            output += "(\(self.suspendFailures)\(tlkLit("p7eku6whw7eajd44y7h5c6tbrxgc4xbt"))"
        }

        for track in sorted {
            let percent = cpuPercent(track)
            if percent < 0.5 && track.sampleCount == 0 {
                continue
            }
            output += String(format: "Thread 0x%llx %@ — %.1f%% cpu, %ld samples\n", track.threadId, track.name.isEmpty ? "(unnamed)" : track.name, percent, track.sampleCount)
            if track.sampleCount > 0 {
                // Below 2% of a thread's own samples the tree is noise from unrelated work.
                let threshold = max(2, track.sampleCount / 50)
                self.appendTree(&output, node: track.root, depth: 0, threshold: threshold)
            }
            output += "\n"
        }

        output += "Binary Images:\n"
        for i in 0 ..< _dyld_image_count() {
            guard let header = _dyld_get_image_header(i) else {
                continue
            }
            let base = UInt(bitPattern: header)
            if !self.imageBases.contains(base) {
                continue
            }
            let path = _dyld_get_image_name(i).map { String(cString: $0) } ?? "?"
            let uuid = imageUUID(UnsafeRawPointer(header)) ?? "?"
            output += String(format: tlkLit("7wlv7plpvw4yw4c4tkijnbtrgfmxe"), base, (path as NSString).lastPathComponent, uuid)
        }
        return output
    }
}

private func imageUUID(_ header: UnsafeRawPointer) -> String? {
    let commandCount = header.load(as: mach_header_64.self).ncmds
    var cursor = header + MemoryLayout<mach_header_64>.size
    for _ in 0 ..< commandCount {
        let command = cursor.load(as: load_command.self)
        if command.cmd == uuidLoadCommand {
            // uuid_command: cmd, cmdsize, then 16 bytes of UUID.
            let bytes = (0 ..< 16).map { cursor.load(fromByteOffset: 8 + $0, as: UInt8.self) }
            return String(format: tlkLit("loa4ebe3dqoaqvjicmspwoennyectkqxrfqe6yby2urukajzoi2ceu6bbrfyylwl7mlhkqa2u4ndk2ljnb3jl2ctcobdmceilfnh3kwjteqvi"),
                          bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
                          bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15])
        }
        if command.cmdsize == 0 {
            break
        }
        cursor += Int(command.cmdsize)
    }
    return nil
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
