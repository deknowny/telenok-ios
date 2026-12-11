import Foundation
import UIKit
import QuartzCore
import TelenokBenchStats

/// Every frame on a display link, the main thread's and the whole process's CPU time, and the memory footprint over a
/// measured window (`reset()` → `report()`).
final class TelenokBenchRecorder: NSObject {
    private var link: CADisplayLink?
    private var last: CFTimeInterval = 0.0
    private var intervals: [Double] = []
    private var refreshMs: Double = 1000.0 / 60.0
    private var memoryBase: Double = 0.0
    private var memoryPeak: Double = 0.0
    private var mainCPU0: Double = 0.0
    private var processCPU0: Double = 0.0
    private var wall0: CFTimeInterval = 0.0
    private var tick = 0
    private let mainThread = mach_thread_self()
    private var onNextFrame: ((CFTimeInterval) -> Void)?

    func start() {
        self.reset()
        guard self.link == nil else {
            return
        }
        let link = CADisplayLink(target: self, selector: #selector(self.frame(_:)))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 30.0, maximum: 120.0, preferred: 120.0)
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        self.link?.invalidate()
        self.link = nil
    }

    /// Starts a new window; the link keeps running.
    func reset() {
        self.last = 0.0
        self.intervals.removeAll(keepingCapacity: true)
        let memory = TelenokBenchProcess.footprintMB()
        self.memoryBase = memory.now
        self.memoryPeak = memory.now
        self.mainCPU0 = TelenokBenchProcess.threadCPUms(self.mainThread)
        self.processCPU0 = TelenokBenchProcess.processCPUms()
        self.wall0 = CACurrentMediaTime()
    }

    /// Calls `f` with the time of the next frame the link sees: the first frame after the current commit.
    func nextFrame(_ f: @escaping (CFTimeInterval) -> Void) {
        self.onNextFrame = f
    }

    @objc private func frame(_ link: CADisplayLink) {
        if let f = self.onNextFrame {
            self.onNextFrame = nil
            f(CACurrentMediaTime())
        }
        let now = link.timestamp
        self.refreshMs = max(link.targetTimestamp - link.timestamp, 1.0 / 120.0) * 1000.0
        self.tick += 1
        if self.tick % 6 == 0 {
            self.memoryPeak = max(self.memoryPeak, TelenokBenchProcess.footprintMB().now)
        }
        guard self.last > 0.0 else {
            self.last = now
            return
        }
        self.intervals.append((now - self.last) * 1000.0)
        self.last = now
    }

    /// The window since `reset()`: frames (`TelenokBenchFrameStats`), CPU and memory.
    func report() -> [String: Any] {
        let wallMs = (CACurrentMediaTime() - self.wall0) * 1000.0
        let mainCPU = TelenokBenchProcess.threadCPUms(self.mainThread) - self.mainCPU0
        let processCPU = TelenokBenchProcess.processCPUms() - self.processCPU0
        let memory = TelenokBenchProcess.footprintMB()
        self.memoryPeak = max(self.memoryPeak, memory.now)
        var result = TelenokBenchFrameStats(intervalsMs: self.intervals, refreshMs: self.refreshMs).dictionary()
        let r = TelenokBenchFrameStats.round
        result["refreshMs"] = r(self.refreshMs, 100.0)
        result["wallMs"] = r(wallMs, 10.0)
        result["mainCpuMs"] = r(mainCPU, 10.0)
        result["mainCpuPercent"] = telenokBenchCPUPercent(cpuMs: mainCPU, wallMs: wallMs)
        result["processCpuMs"] = r(processCPU, 10.0)
        result["processCpuPercent"] = telenokBenchCPUPercent(cpuMs: processCPU, wallMs: wallMs)
        result["memBaselineMB"] = r(self.memoryBase, 10.0)
        result["memPeakMB"] = r(self.memoryPeak, 10.0)
        result["memPeakDeltaMB"] = r(self.memoryPeak - self.memoryBase, 10.0)
        result["memLifetimePeakMB"] = r(memory.peak, 10.0)
        return result
    }
}

/// The process's own numbers through Mach and BSD calls.
enum TelenokBenchProcess {
    /// CPU time of one thread in ms (user + system).
    static func threadCPUms(_ thread: mach_port_t) -> Double {
        var info = thread_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<thread_basic_info>.size / MemoryLayout<integer_t>.size)
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                thread_info(thread, thread_flavor_t(THREAD_BASIC_INFO), $0, &count)
            }
        }
        guard result == KERN_SUCCESS else {
            return 0.0
        }
        let seconds = Double(info.user_time.seconds) + Double(info.system_time.seconds)
        let microseconds = Double(info.user_time.microseconds) + Double(info.system_time.microseconds)
        return seconds * 1000.0 + microseconds / 1000.0
    }

    /// CPU time of the whole process in ms (every thread: background layout and decoding count too).
    static func processCPUms() -> Double {
        var usage = rusage()
        guard getrusage(RUSAGE_SELF, &usage) == 0 else {
            return 0.0
        }
        func ms(_ t: timeval) -> Double {
            return Double(t.tv_sec) * 1000.0 + Double(t.tv_usec) / 1000.0
        }
        return ms(usage.ru_utime) + ms(usage.ru_stime)
    }

    /// The physical footprint now and its lifetime maximum, in MB (what Xcode's memory gauge and jetsam use).
    static func footprintMB() -> (now: Double, peak: Double) {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<integer_t>.size)
        let result = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        guard result == KERN_SUCCESS else {
            return (0.0, 0.0)
        }
        return (Double(info.phys_footprint) / 1_048_576.0, Double(info.ledger_phys_footprint_peak) / 1_048_576.0)
    }

    /// When the process started (the kernel's record, so it includes dyld and everything before `main`), as a
    /// `CFAbsoluteTime`-compatible Unix time in seconds.
    static func processStartUnixTime() -> Double? {
        var info = kinfo_proc()
        var size = MemoryLayout<kinfo_proc>.stride
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
        guard sysctl(&mib, u_int(mib.count), &info, &size, nil, 0) == 0 else {
            return nil
        }
        let start = info.kp_proc.p_un.__p_starttime
        return Double(start.tv_sec) + Double(start.tv_usec) / 1_000_000.0
    }
}
