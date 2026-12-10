import Foundation
import Darwin

// Byte ring for the audio renderer. The storage is mapped twice back to back
// (second half is a vm_remap mirror of the first), so the readable tail and the
// writable head are always one contiguous run even when they wrap. Callers hold
// the renderer's Atomic lock; the counters are plain like the C ring was.
// Заменено на свой Swift, старое: submodules/RingBuffer (TPCircularBuffer).
private struct MirroredBytes {
    let base: UnsafeMutableRawPointer
    let length: Int

    static func allocate(minimumLength: Int) -> MirroredBytes? {
        let page = Int(vm_page_size)
        let length = max(page, (minimumLength + page - 1) / page * page)
        let task = mach_task_self_
        var attempts = 3
        while attempts > 0 {
            attempts -= 1
            var address: vm_address_t = 0
            if vm_allocate(task, &address, vm_size_t(length * 2), VM_FLAGS_ANYWHERE) != KERN_SUCCESS {
                continue
            }
            if vm_deallocate(task, address + vm_address_t(length), vm_size_t(length)) != KERN_SUCCESS {
                vm_deallocate(task, address, vm_size_t(length))
                continue
            }
            var mirror: vm_address_t = address + vm_address_t(length)
            var currentProtection: vm_prot_t = 0
            var maximumProtection: vm_prot_t = 0
            let remapped = vm_remap(task, &mirror, vm_size_t(length), 0, 0, task, address, 0, &currentProtection, &maximumProtection, vm_inherit_t(1) /* VM_INHERIT_DEFAULT */)
            if remapped != KERN_SUCCESS {
                vm_deallocate(task, address, vm_size_t(length))
                continue
            }
            if mirror != address + vm_address_t(length) {
                vm_deallocate(task, mirror, vm_size_t(length))
                vm_deallocate(task, address, vm_size_t(length))
                continue
            }
            guard let base = UnsafeMutableRawPointer(bitPattern: UInt(address)) else {
                vm_deallocate(task, address, vm_size_t(length * 2))
                return nil
            }
            return MirroredBytes(base: base, length: length)
        }
        return nil
    }

    func release() {
        vm_deallocate(mach_task_self_, vm_address_t(UInt(bitPattern: self.base)), vm_size_t(self.length * 2))
    }
}

public final class Nulumikad {
    public let size: Int
    private let storage: MirroredBytes
    private var head: Int = 0
    private var tail: Int = 0
    private var fillCount: Int = 0

    public init(size: Int) {
        self.size = size
        guard let storage = MirroredBytes.allocate(minimumLength: size) else {
            preconditionFailure("RingByteBuffer: cannot map \(size) bytes", file: #fileID)
        }
        self.storage = storage
    }

    deinit {
        self.storage.release()
    }

    private var capacity: Int {
        return self.storage.length
    }

    private func produce(_ count: Int) {
        self.head = (self.head + count) % self.capacity
        self.fillCount += count
        assert(self.fillCount <= self.capacity)
    }

    private func consume(_ count: Int) {
        self.tail = (self.tail + count) % self.capacity
        self.fillCount -= count
        assert(self.fillCount >= 0)
    }

    public func enqueue(data: Data) -> Bool {
        return data.withUnsafeBytes { buffer -> Bool in
            guard let bytes = buffer.baseAddress else {
                return false
            }
            return self.enqueue(bytes, count: data.count)
        }
    }

    public func enqueue(_ bytes: UnsafeRawPointer, count: Int) -> Bool {
        if self.capacity - self.fillCount < count {
            return false
        }
        memcpy(self.storage.base + self.head, bytes, count)
        self.produce(count)
        return true
    }

    public func withMutableHeadBytes(_ f: (UnsafeMutableRawPointer, Int) -> Int) {
        let enqueuedBytes = f(self.storage.base + self.head, self.capacity - self.fillCount)
        self.produce(enqueuedBytes)
    }

    public func dequeue(_ bytes: UnsafeMutableRawPointer, count: Int) -> Int {
        let copiedCount = min(count, self.fillCount)
        if copiedCount != 0 {
            memcpy(bytes, self.storage.base + self.tail, copiedCount)
            self.consume(copiedCount)
        }
        return copiedCount
    }

    public func dequeue(count: Int) -> Data {
        let copiedCount = min(count, self.fillCount)
        if copiedCount == 0 {
            return Data()
        }
        let data = Data(bytes: self.storage.base + self.tail, count: copiedCount)
        self.consume(copiedCount)
        return data
    }

    public func clear() {
        if self.fillCount != 0 {
            self.consume(self.fillCount)
        }
    }

    public var availableBytes: Int {
        return self.fillCount
    }
}
