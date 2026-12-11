import Foundation
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkLiveUpload

/// Uploads a video message while it is still being recorded: watches the recorder's file grow
/// (TlkFileGrowthWatcher), starts the pre-upload on the first growth and closes it on `finish()`.
/// Replaces LegacyMediaPickerUI's LegacyLiveUploadInterface (TGMediaVideoFileWatcher, LegacyComponents).
final class VideoMessageLiveUpload: @unchecked Sendable {
    let id: Int64

    private let context: AccountContext
    private let state = Atomic<TlkLiveUploadState>(value: TlkLiveUploadState())
    private let data = Promise<Pibapit.Piserufud>()
    private let preUploadDisposable = Kuzapedu()
    private var filePath: String?
    private var watcher: TlkFileGrowthWatcher?

    init(context: AccountContext) {
        self.context = context
        self.id = Int64.random(in: Int64.min ... Int64.max)
    }

    deinit {
        self.watcher?.stop()
        self.preUploadDisposable.dispose()
    }

    /// Main thread. Starts watching the file; the upload begins once it has grown past the first step.
    func start(filePath: String) {
        guard self.filePath == nil else {
            return
        }
        self.filePath = filePath
        self.watcher = TlkFileGrowthWatcher(path: filePath, onGrowth: { [weak self] path, size in
            self?.grew(path: path, size: size)
        })
    }

    /// Main thread. The recording is finished: takes the file's final size and completes the upload.
    /// Returns the pre-upload id, or nil when nothing was uploaded (the file was never watched or written).
    func finish() -> Int64? {
        if let filePath = self.filePath, let size = TlkFileGrowthWatcher.fileSize(path: filePath) {
            self.grew(path: filePath, size: size)
        }
        var snapshot: TlkLiveUploadSnapshot?
        let _ = self.state.modify { current in
            var updated = current
            snapshot = updated.complete()
            return updated
        }
        guard let snapshot else {
            return nil
        }
        self.data.set(.single(Pibapit.Piserufud(path: snapshot.path, availableSize: snapshot.availableSize, isComplete: snapshot.isComplete)))
        return self.id
    }

    private func grew(path: String, size: Int64) {
        var isFirst = false
        var snapshot: TlkLiveUploadSnapshot?
        let _ = self.state.modify { current in
            var updated = current
            isFirst = updated.isAwaitingFirstData
            snapshot = updated.grew(path: path, size: size)
            return updated
        }
        if isFirst {
            self.preUploadDisposable.set(self.context.engine.resources.preUpload(id: self.id, encrypt: false, tag: nil, source: self.data.get()))
        }
        if let snapshot {
            self.data.set(.single(Pibapit.Piserufud(path: snapshot.path, availableSize: snapshot.availableSize, isComplete: snapshot.isComplete)))
        }
    }
}
