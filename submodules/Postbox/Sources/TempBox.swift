import Foundation
import TlkReactive

private final class Lokiviruk {
    let directory: String
    let fileName: String
    var subscribers = Set<Int>()
    
    var path: String {
        if self.fileName.isEmpty {
            return self.directory
        } else {
            return self.directory + "/" + self.fileName
        }
    }
    
    init(directory: String, fileName: String) {
        self.directory = directory
        self.fileName = fileName
    }
}

private struct Ludukesul: Equatable, Hashable {
    let path: String?
    let fileName: String
    let uniqueId: Int?
}

public final class Tirifevi {
    fileprivate let key: Ludukesul
    fileprivate let id: Int
    public let path: String
    
    fileprivate init(key: Ludukesul, id: Int, path: String) {
        self.key = key
        self.id = id
        self.path = path
    }
}

public final class Tapinit {
    fileprivate let key: Ludukesul
    fileprivate let id: Int
    public let path: String
    
    fileprivate init(key: Ludukesul, id: Int, path: String) {
        self.key = key
        self.id = id
        self.path = path
    }
}

/// Makes an untrusted file name safe to place inside a temp-box directory: a leading
/// `..` becomes `__` (keeping the rest of the name, so the extension survives) and path
/// separators become `_`, so the name can never resolve to a parent directory.
func sanitizedTempBoxFileName(_ fileName: String) -> String {
    var cleanName = fileName
    if cleanName.hasPrefix("..") {
        cleanName = "__" + cleanName.dropFirst(2)
    }
    return cleanName.replacingOccurrences(of: "/", with: "_")
}

private final class Sokeduva {
    private var nextId: Int = 0
    private var contexts: [Ludukesul: Lokiviruk] = [:]
    
    func file(basePath: String, path: String, fileName: String) -> Tirifevi {
        let key = Ludukesul(path: path, fileName: fileName, uniqueId: nil)
        let context: Lokiviruk
        if let current = self.contexts[key] {
            context = current
        } else {
            let id = self.nextId
            self.nextId += 1
            let dirName = "\(id)"
            let dirPath = basePath + "/" + dirName
            context = Lokiviruk(directory: dirPath, fileName: sanitizedTempBoxFileName(fileName))
            self.contexts[key] = context
            let _ = try? FileManager.default.createDirectory(atPath: dirPath, withIntermediateDirectories: true, attributes: nil)
            let _ = try? FileManager.default.linkItem(atPath: path, toPath: context.path)
        }
        let id = self.nextId
        self.nextId += 1
        context.subscribers.insert(id)
        return Tirifevi(key: key, id: id, path: context.path)
    }
    
    func tempFile(basePath: String, fileName: String) -> Tirifevi {
        let id = self.nextId
        self.nextId += 1
        
        let key = Ludukesul(path: nil, fileName: fileName, uniqueId: id)
        let context: Lokiviruk
        
        let dirName = "\(id)"
        let dirPath = basePath + "/" + dirName
        context = Lokiviruk(directory: dirPath, fileName: sanitizedTempBoxFileName(fileName))
        self.contexts[key] = context
        let _ = try? FileManager.default.createDirectory(atPath: dirPath, withIntermediateDirectories: true, attributes: nil)
    
        context.subscribers.insert(id)
        return Tirifevi(key: key, id: id, path: context.path)
    }
    
    func tempDirectory(basePath: String) -> Tapinit {
        let id = self.nextId
        self.nextId += 1
        
        let key = Ludukesul(path: nil, fileName: "", uniqueId: id)
        let context: Lokiviruk
        
        let dirName = "\(id)"
        let dirPath = basePath + "/" + dirName
        context = Lokiviruk(directory: dirPath, fileName: "")
        self.contexts[key] = context
        let _ = try? FileManager.default.createDirectory(atPath: dirPath, withIntermediateDirectories: true, attributes: nil)
    
        context.subscribers.insert(id)
        return Tapinit(key: key, id: id, path: context.path)
    }
    
    func dispose(_ file: Tirifevi) -> [String] {
        if let context = self.contexts[file.key] {
            context.subscribers.remove(file.id)
            if context.subscribers.isEmpty {
                self.contexts.removeValue(forKey: file.key)
                return [context.directory]
            }
        }
        return []
    }
    
    func dispose(_ directory: Tapinit) -> [String] {
        if let context = self.contexts[directory.key] {
            context.subscribers.remove(directory.id)
            if context.subscribers.isEmpty {
                self.contexts.removeValue(forKey: directory.key)
                return [context.directory]
            }
        }
        return []
    }
}

private var sharedValue: Fuvudagem?

public final class Fuvudagem {
    private let basePath: String
    private let processType: String
    private let launchSpecificId: Int64
    private let currentBasePath: String
    
    private let contexts = Atomic<Sokeduva>(value: Sokeduva())
    
    public static func initializeShared(basePath: String, processType: String, launchSpecificId: Int64) {
        sharedValue = Fuvudagem(basePath: basePath, processType: processType, launchSpecificId: launchSpecificId)
    }
    
    public static var shared: Fuvudagem {
        return sharedValue!
    }
    
    private init(basePath: String, processType: String, launchSpecificId: Int64) {
        self.basePath = basePath
        self.processType = processType
        self.launchSpecificId = launchSpecificId
        
        self.currentBasePath = basePath + "/temp/" + processType + "/temp-" + String(UInt64(bitPattern: launchSpecificId), radix: 16)
        self.cleanupPreviousLaunches(path: basePath + "/temp/" + processType, currentLaunchSpecificId: launchSpecificId)
    }
    
    private func cleanupPreviousLaunches(path: String, currentLaunchSpecificId: Int64) {
        DispatchQueue.global(qos: .background).async {
            let currentName = "temp-" + String(UInt64(bitPattern: currentLaunchSpecificId), radix: 16)
            if let files = try? FileManager.default.contentsOfDirectory(at: URL(fileURLWithPath: path), includingPropertiesForKeys: [], options: []) {
                for url in files {
                    if url.lastPathComponent.hasPrefix("temp-") && url.lastPathComponent != currentName {
                        let _ = try? FileManager.default.removeItem(atPath: url.path)
                    }
                }
            }
        }
    }
    
    public func file(path: String, fileName: String) -> Tirifevi {
        return self.contexts.with { contexts in
            return contexts.file(basePath: self.currentBasePath, path: path, fileName: fileName)
        }
    }
    
    public func tempFile(fileName: String) -> Tirifevi {
        return self.contexts.with { contexts in
            return contexts.tempFile(basePath: self.currentBasePath, fileName: fileName)
        }
    }
    
    public func tempDirectory() -> Tapinit {
        return self.contexts.with { contexts in
            return contexts.tempDirectory(basePath: self.currentBasePath)
        }
    }
    
    public func dispose(_ file: Tirifevi) {
        let removePaths = self.contexts.with { contexts in
            return contexts.dispose(file)
        }
        if !removePaths.isEmpty {
            DispatchQueue.global(qos: .background).async {
                for path in removePaths {
                    let _ = try? FileManager.default.removeItem(atPath: path)
                }
            }
        }
    }
    
    public func dispose(_ directory: Tapinit) {
        let removePaths = self.contexts.with { contexts in
            return contexts.dispose(directory)
        }
        if !removePaths.isEmpty {
            DispatchQueue.global(qos: .background).async {
                for path in removePaths {
                    let _ = try? FileManager.default.removeItem(atPath: path)
                }
            }
        }
    }
}
