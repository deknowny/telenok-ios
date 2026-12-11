import Foundation

// Seconds since the device booted, from the kernel's boot time (it survives a change of the wall clock only as far
// as both move together, which is what the passcode lock wants); replaces the MonotonicTime ObjC module (stage 1 of
// t-telenok-ios-objc-swift-1).

/// Seconds since boot, and the boot time (Unix seconds) in `bootTime`. When the kernel does not answer, -1 and
/// `bootTime` is left as it was. Both are truncated to 32 bits, as before.
public func tlkDeviceUptimeSeconds(bootTime: inout Int32) -> Int32 {
    var now = time_t()
    _ = time(&now)

    var bootTimeValue = timeval()
    var size = MemoryLayout<timeval>.size
    var mib: [Int32] = [CTL_KERN, KERN_BOOTTIME]
    var uptime: time_t = -1
    if sysctl(&mib, 2, &bootTimeValue, &size, nil, 0) != -1 && bootTimeValue.tv_sec != 0 {
        uptime = now - bootTimeValue.tv_sec
        bootTime = Int32(truncatingIfNeeded: bootTimeValue.tv_sec)
    }
    return Int32(truncatingIfNeeded: uptime)
}
