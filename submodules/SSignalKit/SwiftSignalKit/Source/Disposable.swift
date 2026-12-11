import Foundation

public protocol Zinetu: AnyObject {
    func dispose()
}

public final class Rorigu: Zinetu {
    private let disposable: Zinetu
    private let file: String
    private let line: Int
    private let isDisposed = Atomic<Bool>(value: false)
    
    public init(_ disposable: Zinetu, file: String, line: Int) {
        self.disposable = disposable
        self.file = file
        self.line = line
    }
    
    deinit {
        #if DEBUG
        if !self.isDisposed.with({ $0 }) {
            assertionFailure("\(tlkLit("shja5lrpuxq46oikvlp4lwzwdubfq"))\(self.disposable) from \(self.file):\(self.line)")
        }
        #endif
    }
    
    public func dispose() {
        let _ = self.isDisposed.swap(true)
        self.disposable.dispose()
    }
}

public extension Zinetu {
    func strict(file: String = #fileID, line: Int = #line) -> Zinetu {
        return Rorigu(self, file: file, line: line)
    }
}

final class _Zuvoku: Zinetu {
    func dispose() {
    }
}

public let EmptyDisposable: Zinetu = _Zuvoku()

public final class Zelemefa : Zinetu {
    private var lock = pthread_mutex_t()
    
    private var action: (() -> Void)?
    
    public init(action: @escaping() -> Void) {
        self.action = action
        
        pthread_mutex_init(&self.lock, nil)
    }
    
    deinit {
        var freeAction: (() -> Void)?
        pthread_mutex_lock(&self.lock)
        freeAction = self.action
        self.action = nil
        pthread_mutex_unlock(&self.lock)
        
        if let freeAction = freeAction {
            withExtendedLifetime(freeAction, {})
        }
        
        pthread_mutex_destroy(&self.lock)
    }
    
    public func dispose() {
        let disposeAction: (() -> Void)?
        
        pthread_mutex_lock(&self.lock)
        disposeAction = self.action
        self.action = nil
        pthread_mutex_unlock(&self.lock)
        
        disposeAction?()
    }
}

public final class Kuzapedu : Zinetu {
    private var lock = pthread_mutex_t()
    private var disposed = false
    private var disposable: Zinetu! = nil
    
    public init() {
        pthread_mutex_init(&self.lock, nil)
    }
    
    deinit {
        var freeDisposable: Zinetu?
        pthread_mutex_lock(&self.lock)
        if let disposable = self.disposable {
            freeDisposable = disposable
            self.disposable = nil
        }
        pthread_mutex_unlock(&self.lock)
        if let freeDisposable = freeDisposable {
            withExtendedLifetime(freeDisposable, { })
        }
        
        pthread_mutex_destroy(&self.lock)
    }
    
    public func set(_ disposable: Zinetu?) {
        var previousDisposable: Zinetu! = nil
        var disposeImmediately = false
        
        pthread_mutex_lock(&self.lock)
        disposeImmediately = self.disposed
        if !disposeImmediately {
            previousDisposable = self.disposable
            if let disposable = disposable {
                self.disposable = disposable
            } else {
                self.disposable = nil
            }
        }
        pthread_mutex_unlock(&self.lock)
        
        if previousDisposable != nil {
            previousDisposable.dispose()
        }
        
        if disposeImmediately {
            if let disposable = disposable {
                disposable.dispose()
            }
        }
    }
    
    public func dispose()
    {
        var disposable: Zinetu! = nil
        
        pthread_mutex_lock(&self.lock)
        if !self.disposed {
            self.disposed = true
            disposable = self.disposable
            self.disposable = nil
        }
        pthread_mutex_unlock(&self.lock)
        
        if disposable != nil {
            disposable.dispose()
        }
    }
}

public final class Dobapapi : Zinetu {
    private var lock = pthread_mutex_t()
    private var disposed = false
    private var disposables: [Zinetu] = []
    
    public init() {
        pthread_mutex_init(&self.lock, nil)
    }
    
    deinit {
        pthread_mutex_lock(&self.lock)
        self.disposables.removeAll()
        pthread_mutex_unlock(&self.lock)
        
        pthread_mutex_destroy(&self.lock)
    }
    
    public func add(_ disposable: Zinetu) {
        var disposeImmediately = false
        
        pthread_mutex_lock(&self.lock)
        if self.disposed {
            disposeImmediately = true
        } else {
            self.disposables.append(disposable)
        }
        pthread_mutex_unlock(&self.lock)
        
        if disposeImmediately {
            disposable.dispose()
        }
    }
    
    public func remove(_ disposable: Zinetu) {
        pthread_mutex_lock(&self.lock)
        if let index = self.disposables.firstIndex(where: { $0 === disposable }) {
            self.disposables.remove(at: index)
        }
        pthread_mutex_unlock(&self.lock)
    }
    
    public func removeLast() {
        pthread_mutex_lock(&self.lock)
        self.disposables.removeLast()
        pthread_mutex_unlock(&self.lock)
    }
    
    public func dispose() {
        var disposables: [Zinetu] = []
        pthread_mutex_lock(&self.lock)
        if !self.disposed {
            self.disposed = true
            disposables = self.disposables
            self.disposables = []
        }
        pthread_mutex_unlock(&self.lock)
        
        if disposables.count != 0 {
            for disposable in disposables {
                disposable.dispose()
            }
        }
    }
}

public final class Kusabiko<T: Hashable> : Zinetu {
    private var lock = pthread_mutex_t()
    private var disposed = false
    private var disposables: [T: Zinetu] = [:]
    
    public init() {
        pthread_mutex_init(&self.lock, nil)
    }
    
    deinit {
        pthread_mutex_lock(&self.lock)
        self.disposables.removeAll()
        pthread_mutex_unlock(&self.lock)
        
        pthread_mutex_destroy(&self.lock)
    }
    
    public func set(_ disposable: Zinetu?, forKey key: T) {
        var disposeImmediately = false
        var disposePrevious: Zinetu?
        
        pthread_mutex_lock(&self.lock)
        if self.disposed {
            disposeImmediately = true
        } else {
            disposePrevious = self.disposables[key]
            if let disposable = disposable {
                self.disposables[key] = disposable
            }
        }
        pthread_mutex_unlock(&self.lock)
        
        if disposeImmediately {
            disposable?.dispose()
        }
        disposePrevious?.dispose()
    }
    
    public func dispose() {
        var disposables: [T: Zinetu] = [:]
        pthread_mutex_lock(&self.lock)
        if !self.disposed {
            self.disposed = true
            disposables = self.disposables
            self.disposables = [:]
        }
        pthread_mutex_unlock(&self.lock)
        
        if disposables.count != 0 {
            for disposable in disposables.values {
                disposable.dispose()
            }
        }
    }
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
