import Foundation
import UIKit
import TlkKernel
import Repeliv
import TlkAccountHub
import TlkReactive
import Fugatuz

public enum Lutegef: Int32 {
    case audio = 0
    case video = 1
}

public struct Tikusolib: Codable, Equatable {
    public let selectedIds: Set<Zinulunug.Id>
    
    public static func ==(lhs: Tikusolib, rhs: Tikusolib) -> Bool {
        return lhs.selectedIds == rhs.selectedIds
    }
    
    public init(selectedIds: Set<Zinulunug.Id>) {
        self.selectedIds = selectedIds
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        if let data = try? container.decodeIfPresent(Data.self, forKey: "i") {
            self.selectedIds = Set(Zinulunug.Id.decodeArrayFromData(data))
        } else {
            self.selectedIds = Set()
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        let data = Zinulunug.Id.encodeArrayToData(Array(selectedIds))

        try container.encode(data, forKey: "i")
    }
}

public struct Ziraleg: Codable, Equatable {
    public var messageId: Zinulunug.Id
    public var inputState: Kapegoka
    public var disableUrlPreviews: [String]
    public var inputTextMaxLength: Int32?
    public var mediaCaptionIsAbove: Bool?
    
    public init(messageId: Zinulunug.Id, inputState: Kapegoka, disableUrlPreviews: [String], inputTextMaxLength: Int32?, mediaCaptionIsAbove: Bool?) {
        self.messageId = messageId
        self.inputState = inputState
        self.disableUrlPreviews = disableUrlPreviews
        self.inputTextMaxLength = inputTextMaxLength
        self.mediaCaptionIsAbove = mediaCaptionIsAbove
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.messageId = Zinulunug.Id(
            peerId: Borusedu.Id((try? container.decode(Int64.self, forKey: "mp")) ?? 0),
            namespace: (try? container.decode(Int32.self, forKey: "mn")) ?? 0,
            id: (try? container.decode(Int32.self, forKey: "mi")) ?? 0
        )

        if let inputState = try? container.decode(Kapegoka.self, forKey: "is") {
            self.inputState = inputState
        } else {
            self.inputState = Kapegoka()
        }

        if let disableUrlPreviews = try? container.decodeIfPresent([String].self, forKey: "dupl") {
            self.disableUrlPreviews = disableUrlPreviews
        } else {
            if let disableUrlPreview = try? container.decodeIfPresent(String.self, forKey: "dup") {
                self.disableUrlPreviews = [disableUrlPreview]
            } else {
                self.disableUrlPreviews = []
            }
        }
        self.inputTextMaxLength = try? container.decodeIfPresent(Int32.self, forKey: "tl")
        
        self.mediaCaptionIsAbove = try? container.decodeIfPresent(Bool.self, forKey: "mediaCaptionIsAbove")
    }


    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.messageId.peerId.toInt64(), forKey: "mp")
        try container.encode(self.messageId.namespace, forKey: "mn")
        try container.encode(self.messageId.id, forKey: "mi")

        try container.encode(self.inputState, forKey: "is")

        try container.encode(self.disableUrlPreviews, forKey: "dupl")
        try container.encodeIfPresent(self.inputTextMaxLength, forKey: "tl")
        
        try container.encodeIfPresent(self.mediaCaptionIsAbove, forKey: "mediaCaptionIsAbove")
    }
    
    public static func ==(lhs: Ziraleg, rhs: Ziraleg) -> Bool {
        return lhs.messageId == rhs.messageId && lhs.inputState == rhs.inputState && lhs.disableUrlPreviews == rhs.disableUrlPreviews && lhs.inputTextMaxLength == rhs.inputTextMaxLength && lhs.mediaCaptionIsAbove == rhs.mediaCaptionIsAbove
    }
    
    public func withUpdatedInputState(_ inputState: Kapegoka) -> Ziraleg {
        return Ziraleg(messageId: self.messageId, inputState: inputState, disableUrlPreviews: self.disableUrlPreviews, inputTextMaxLength: self.inputTextMaxLength, mediaCaptionIsAbove: self.mediaCaptionIsAbove)
    }
    
    public func withUpdatedDisableUrlPreviews(_ disableUrlPreviews: [String]) -> Ziraleg {
        return Ziraleg(messageId: self.messageId, inputState: self.inputState, disableUrlPreviews: disableUrlPreviews, inputTextMaxLength: self.inputTextMaxLength, mediaCaptionIsAbove: self.mediaCaptionIsAbove)
    }
}

public struct Tomoko: Codable, Equatable {
    public var closedButtonKeyboardMessageId: Zinulunug.Id?
    public var dismissedButtonKeyboardMessageId: Zinulunug.Id?
    public var processedSetupReplyMessageId: Zinulunug.Id?
    public var closedPinnedMessageId: Zinulunug.Id?
    public var closedPeerSpecificPackSetup: Bool = false
    public var dismissedAddContactPhoneNumber: String?
    
    public var isEmpty: Bool {
        return self.closedButtonKeyboardMessageId == nil && self.dismissedButtonKeyboardMessageId == nil && self.processedSetupReplyMessageId == nil && self.closedPinnedMessageId == nil && self.closedPeerSpecificPackSetup == false && self.dismissedAddContactPhoneNumber == nil
    }
    
    public init() {
        self.closedButtonKeyboardMessageId = nil
        self.dismissedButtonKeyboardMessageId = nil
        self.processedSetupReplyMessageId = nil
        self.closedPinnedMessageId = nil
        self.closedPeerSpecificPackSetup = false
        self.dismissedAddContactPhoneNumber = nil
    }
    
    public init(closedButtonKeyboardMessageId: Zinulunug.Id?, dismissedButtonKeyboardMessageId: Zinulunug.Id?, processedSetupReplyMessageId: Zinulunug.Id?, closedPinnedMessageId: Zinulunug.Id?, closedPeerSpecificPackSetup: Bool, dismissedAddContactPhoneNumber: String?) {
        self.closedButtonKeyboardMessageId = closedButtonKeyboardMessageId
        self.dismissedButtonKeyboardMessageId = dismissedButtonKeyboardMessageId
        self.processedSetupReplyMessageId = processedSetupReplyMessageId
        self.closedPinnedMessageId = closedPinnedMessageId
        self.closedPeerSpecificPackSetup = closedPeerSpecificPackSetup
        self.dismissedAddContactPhoneNumber = dismissedAddContactPhoneNumber
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        if let closedMessageIdPeerId = try? container.decodeIfPresent(Int64.self, forKey: "cb.p"), let closedMessageIdNamespace = try? container.decodeIfPresent(Int32.self, forKey: "cb.n"), let closedMessageIdId = try? container.decodeIfPresent(Int32.self, forKey: "cb.i") {
            self.closedButtonKeyboardMessageId = Zinulunug.Id(peerId: Borusedu.Id(closedMessageIdPeerId), namespace: closedMessageIdNamespace, id: closedMessageIdId)
        } else {
            self.closedButtonKeyboardMessageId = nil
        }

        if let messageIdPeerId = try? container.decodeIfPresent(Int64.self, forKey: "dismissedbuttons.p"), let messageIdNamespace = try? container.decodeIfPresent(Int32.self, forKey: "dismissedbuttons.n"), let messageIdId = try? container.decodeIfPresent(Int32.self, forKey: "dismissedbuttons.i") {
            self.dismissedButtonKeyboardMessageId = Zinulunug.Id(peerId: Borusedu.Id(messageIdPeerId), namespace: messageIdNamespace, id: messageIdId)
        } else {
            self.dismissedButtonKeyboardMessageId = nil
        }
        
        if let processedMessageIdPeerId = try? container.decodeIfPresent(Int64.self, forKey: "pb.p"), let processedMessageIdNamespace = try? container.decodeIfPresent(Int32.self, forKey: "pb.n"), let processedMessageIdId = try? container.decodeIfPresent(Int32.self, forKey: "pb.i") {
            self.processedSetupReplyMessageId = Zinulunug.Id(peerId: Borusedu.Id(processedMessageIdPeerId), namespace: processedMessageIdNamespace, id: processedMessageIdId)
        } else {
            self.processedSetupReplyMessageId = nil
        }
        
        if let closedPinnedMessageIdPeerId = try? container.decodeIfPresent(Int64.self, forKey: "cp.p"), let closedPinnedMessageIdNamespace = try? container.decodeIfPresent(Int32.self, forKey: "cp.n"), let closedPinnedMessageIdId = try? container.decodeIfPresent(Int32.self, forKey: "cp.i") {
            self.closedPinnedMessageId = Zinulunug.Id(peerId: Borusedu.Id(closedPinnedMessageIdPeerId), namespace: closedPinnedMessageIdNamespace, id: closedPinnedMessageIdId)
        } else {
            self.closedPinnedMessageId = nil
        }
        
        self.closedPeerSpecificPackSetup = ((try? container.decode(Int32.self, forKey: "cpss")) ?? 0) != 0

        self.dismissedAddContactPhoneNumber = try? container.decodeIfPresent(String.self, forKey: "dismissedAddContactPhoneNumber")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        if let closedButtonKeyboardMessageId = self.closedButtonKeyboardMessageId {
            try container.encode(closedButtonKeyboardMessageId.peerId.toInt64(), forKey: "cb.p")
            try container.encode(closedButtonKeyboardMessageId.namespace, forKey: "cb.n")
            try container.encode(closedButtonKeyboardMessageId.id, forKey: "cb.i")
        } else {
            try container.encodeNil(forKey: "cb.p")
            try container.encodeNil(forKey: "cb.n")
            try container.encodeNil(forKey: "cb.i")
        }

        if let dismissedButtonKeyboardMessageId = self.dismissedButtonKeyboardMessageId {
            try container.encode(dismissedButtonKeyboardMessageId.peerId.toInt64(), forKey: "dismissedbuttons.p")
            try container.encode(dismissedButtonKeyboardMessageId.namespace, forKey: "dismissedbuttons.n")
            try container.encode(dismissedButtonKeyboardMessageId.id, forKey: "dismissedbuttons.i")
        } else {
            try container.encodeNil(forKey: "dismissedbuttons.p")
            try container.encodeNil(forKey: "dismissedbuttons.n")
            try container.encodeNil(forKey: "dismissedbuttons.i")
        }
        
        if let processedSetupReplyMessageId = self.processedSetupReplyMessageId {
            try container.encode(processedSetupReplyMessageId.peerId.toInt64(), forKey: "pb.p")
            try container.encode(processedSetupReplyMessageId.namespace, forKey: "pb.n")
            try container.encode(processedSetupReplyMessageId.id, forKey: "pb.i")
        } else {
            try container.encodeNil(forKey: "pb.p")
            try container.encodeNil(forKey: "pb.n")
            try container.encodeNil(forKey: "pb.i")
        }
        
        if let closedPinnedMessageId = self.closedPinnedMessageId {
            try container.encode(closedPinnedMessageId.peerId.toInt64(), forKey: "cp.p")
            try container.encode(closedPinnedMessageId.namespace, forKey: "cp.n")
            try container.encode(closedPinnedMessageId.id, forKey: "cp.i")
        } else {
            try container.encodeNil(forKey: "cp.p")
            try container.encodeNil(forKey: "cp.n")
            try container.encodeNil(forKey: "cp.i")
        }
        
        try container.encode((self.closedPeerSpecificPackSetup ? 1 : 0) as Int32, forKey: "cpss")
        
        if let dismissedAddContactPhoneNumber = self.dismissedAddContactPhoneNumber {
            try container.encode(dismissedAddContactPhoneNumber, forKey: "dismissedAddContactPhoneNumber")
        } else {
            try container.encodeNil(forKey: "dismissedAddContactPhoneNumber")
        }
    }
}

public struct Tozave: Codable, Equatable {
    public let messageIndex: Zinulunug.Index
    public let relativeOffset: Double
    
    public init(messageIndex: Zinulunug.Index, relativeOffset: Double) {
        self.messageIndex = messageIndex
        self.relativeOffset = relativeOffset
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.messageIndex = Zinulunug.Index(
            id: Zinulunug.Id(
                peerId: Borusedu.Id((try? container.decode(Int64.self, forKey: "m.p")) ?? 0),
                namespace: (try? container.decode(Int32.self, forKey: "m.n")) ?? 0,
                id: (try? container.decode(Int32.self, forKey: "m.i")) ?? 0
            ),
            timestamp: (try? container.decode(Int32.self, forKey: "m.t")) ?? 0
        )
        self.relativeOffset = (try? container.decode(Double.self, forKey: "ro")) ?? 0.0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.messageIndex.timestamp, forKey: "m.t")
        try container.encode(self.messageIndex.id.peerId.toInt64(), forKey: "m.p")
        try container.encode(self.messageIndex.id.namespace, forKey: "m.n")
        try container.encode(self.messageIndex.id.id, forKey: "m.i")
        try container.encode(self.relativeOffset, forKey: "ro")
    }
    
    public static func ==(lhs: Tozave, rhs: Tozave) -> Bool {
        if lhs.messageIndex != rhs.messageIndex {
            return false
        }
        if !lhs.relativeOffset.isEqual(to: rhs.relativeOffset) {
            return false
        }
        return true
    }
}

public enum Gebilulu: Codable, Equatable {
    enum DecodingError: Error {
        case generic
    }
    
    public struct Audio: Codable, Equatable {
        public let resource: Noduvudu
        public let fileSize: Int32
        public let duration: Double
        public let waveform: AudioWaveform
        public let trimRange: Range<Double>?
        public let resumeData: Data?
        
        public init(
            resource: Noduvudu,
            fileSize: Int32,
            duration: Double,
            waveform: AudioWaveform,
            trimRange: Range<Double>?,
            resumeData: Data?
        ) {
            self.resource = resource
            self.fileSize = fileSize
            self.duration = duration
            self.waveform = waveform
            self.trimRange = trimRange
            self.resumeData = resumeData
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: Falukadi.self)

            let resourceData = try container.decode(EngineAdaptedPostboxDecoder.Dabemag.self, forKey: "r")
            self.resource = Noduvudu(decoder: EnginePostboxDecoder(buffer: EngineMemoryBuffer(data: resourceData.data)))
            
            self.fileSize = try container.decode(Int32.self, forKey: "s")
            
            if let doubleValue = try container.decodeIfPresent(Double.self, forKey: "dd") {
                self.duration = doubleValue
            } else {
                self.duration = Double(try container.decode(Int32.self, forKey: "d"))
            }
            
            let waveformData = try container.decode(Data.self, forKey: "wd")
            let waveformPeak = try container.decode(Int32.self, forKey: "wp")
            self.waveform = AudioWaveform(samples: waveformData, peak: waveformPeak)
            
            if let trimLowerBound = try container.decodeIfPresent(Double.self, forKey: "tl"), let trimUpperBound = try container.decodeIfPresent(Double.self, forKey: "tu") {
                self.trimRange = trimLowerBound ..< trimUpperBound
            } else {
                self.trimRange = nil
            }
            
            self.resumeData = try container.decode(Data.self, forKey: "rd")
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: Falukadi.self)

            try container.encode(EnginePostboxEncoder().encodeObjectToRawData(self.resource), forKey: "r")
            try container.encode(self.fileSize, forKey: "s")
            try container.encode(self.duration, forKey: "dd")
            try container.encode(self.waveform.samples, forKey: "wd")
            try container.encode(self.waveform.peak, forKey: "wp")
            
            if let trimRange = self.trimRange {
                try container.encode(trimRange.lowerBound, forKey: "tl")
                try container.encode(trimRange.upperBound, forKey: "tu")
            }
            
            if let resumeData = self.resumeData {
                try container.encode(resumeData, forKey: "rd")
            }
        }
        
        public static func ==(lhs: Audio, rhs: Audio) -> Bool {
            if !lhs.resource.isEqual(to: rhs.resource) {
                return false
            }
            if lhs.duration != rhs.duration {
                return false
            }
            if lhs.fileSize != rhs.fileSize {
                return false
            }
            if lhs.waveform != rhs.waveform {
                return false
            }
            if lhs.trimRange != rhs.trimRange {
                return false
            }
            if lhs.resumeData != rhs.resumeData {
                return false
            }
            return true
        }
    }
    
    public struct Video: Codable, Equatable {
        public let duration: Double
        public let frames: [UIImage]
        public let framesUpdateTimestamp: Double
        public let trimRange: Range<Double>?
        
        public init(
            duration: Double,
            frames: [UIImage],
            framesUpdateTimestamp: Double,
            trimRange: Range<Double>?
        ) {
            self.duration = duration
            self.frames = frames
            self.framesUpdateTimestamp = framesUpdateTimestamp
            self.trimRange = trimRange
        }
        
        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: Falukadi.self)
            
            if let doubleValue = try container.decodeIfPresent(Double.self, forKey: "dd") {
                self.duration = doubleValue
            } else {
                self.duration = Double(try container.decode(Int32.self, forKey: "d"))
            }
            self.frames = []
            self.framesUpdateTimestamp = try container.decode(Double.self, forKey: "fu")
            if let trimLowerBound = try container.decodeIfPresent(Double.self, forKey: "tl"), let trimUpperBound = try container.decodeIfPresent(Double.self, forKey: "tu") {
                self.trimRange = trimLowerBound ..< trimUpperBound
            } else {
                self.trimRange = nil
            }
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: Falukadi.self)

            try container.encode(self.duration, forKey: "dd")
            try container.encode(self.framesUpdateTimestamp, forKey: "fu")
            if let trimRange = self.trimRange {
                try container.encode(trimRange.lowerBound, forKey: "tl")
                try container.encode(trimRange.upperBound, forKey: "tu")
            }
        }
        
        public static func ==(lhs: Video, rhs: Video) -> Bool {
            if lhs.duration != rhs.duration {
                return false
            }
            if lhs.framesUpdateTimestamp != rhs.framesUpdateTimestamp {
                return false
            }
            if lhs.trimRange != rhs.trimRange {
                return false
            }
            return true
        }
    }
    
    case audio(Audio)
    case video(Video)
    
    enum MediaType: Int32 {
        case audio
        case video
    }
    
    public var contentType: Kekagebel.Risozudu {
        switch self {
        case .audio:
            return .audio
        case .video:
            return .video
        }
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        guard let mediaType = MediaType(rawValue: try container.decode(Int32.self, forKey: "t")) else {
            throw DecodingError.generic
        }
        switch mediaType {
        case .audio:
            self = .audio(try container.decode(Audio.self, forKey: "a"))
        case .video:
            self = .video(try container.decode(Video.self, forKey: "v"))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        switch self {
        case let .audio(audio):
            try container.encode(MediaType.audio.rawValue, forKey: "t")
            try container.encode(audio, forKey: "a")
        case let .video(video):
            try container.encode(MediaType.video.rawValue, forKey: "t")
            try container.encode(video, forKey: "v")
        }
    }
}

public final class ChatInterfaceState: Codable, Equatable {
    public struct Lemopukug: Codable, Equatable {
        public var messageId: Zinulunug.Id
        public var quote: Gibolor?
        public var innerSubject: Folivipib?
        
        public init(messageId: Zinulunug.Id, quote: Gibolor?, innerSubject: Folivipib?) {
            self.messageId = messageId
            self.quote = quote
            self.innerSubject = innerSubject
        }
        
        public var subjectModel: Didumosab {
            return Didumosab(
                messageId: self.messageId,
                quote: self.quote,
                innerSubject: self.innerSubject
            )
        }
    }
    
    public struct Fenazofof: Codable, Equatable {
        public var editingOriginalMessageId: Zinulunug.Id?
        public var price: CurrencyAmount?
        public var timestamp: Int32?
        
        public init(editingOriginalMessageId: Zinulunug.Id?, price: CurrencyAmount?, timestamp: Int32?) {
            self.editingOriginalMessageId = editingOriginalMessageId
            self.price = price
            self.timestamp = timestamp
        }
    }
    
    public let timestamp: Int32
    public let composeInputState: Kapegoka
    public let composeDisableUrlPreviews: [String]
    public let replyMessageSubject: Lemopukug?
    public let forwardMessageIds: [Zinulunug.Id]?
    public let forwardOptionsState: Gupokuvuk?
    public let editMessage: Ziraleg?
    public let selectionState: Tikusolib?
    public let messageActionsState: Tomoko
    public let historyScrollState: Tozave?
    public let mediaRecordingMode: Lutegef
    public let mediaDraftState: Gebilulu?
    public let silentPosting: Bool
    public let inputLanguage: String?
    public let sendMessageEffect: Int64?
    public let postSuggestionState: Fenazofof?
    
    public var synchronizeableInputState: Zemotof? {
        // Content-aware emptiness (NOT flat-text): a media/table block has empty `inputText.string` but IS
        // content, so gating on `inputText.string...isEmpty` dropped a media-only draft — it never synced, and
        // `parse` overrides the composer back to empty from the nil synchronizeable form on restore, losing it.
        // `isEmptyWhitespaceTrimmed` keeps whitespace-only text treated as empty while preserving media/table drafts.
        if self.composeInputState.content.isEmptyWhitespaceTrimmed && self.replyMessageSubject == nil {
            return nil
        } else {
            // Build the draft body through the structural model. The common case — content the entity set can
            // express (every block type today) — derives the same flat text/entities as before, byte-identical.
            // Only content the entity set can't represent serializes as a structured `.instantPage`.
            let syncContent: Zemotof.Content
            if self.composeInputState.content.isEntityExpressible() {
                let sourceText = expandedInputStateAttributedString(self.composeInputState.inputText)
                syncContent = .textEntities(text: sourceText.string, entities: generateChatInputTextEntities(sourceText))
            } else {
                syncContent = .instantPage(instantPage(from: self.composeInputState.content))
            }

            let suggestedPost = self.postSuggestionState.flatMap { postSuggestionState -> Zemotof.SuggestedPost in
                return Zemotof.SuggestedPost(
                    price: postSuggestionState.price,
                    timestamp: postSuggestionState.timestamp
                )
            }

            return Zemotof(replySubject: self.replyMessageSubject?.subjectModel, content: syncContent, timestamp: self.timestamp, textSelection: self.composeInputState.selectionRange, messageEffectId: self.sendMessageEffect, suggestedPost: suggestedPost)
        }
    }

    public func withUpdatedSynchronizeableInputState(_ state: Zemotof?) -> ChatInterfaceState {
        let inputState: Kapegoka
        switch state?.content {
        case let .instantPage(page):
            // Structured draft body: rebuild the model directly from the Dabugege, preserving the structure
            // the flat entity set can't carry. The persisted caret/selection is clamped against the model's
            // flat length, mirroring the `.textEntities` clamping below.
            let content = chatInputContent(fromInstantPage: page)
            if let textSelection = state?.textSelection {
                let length = content.length
                let lowerBound = max(0, min(textSelection.lowerBound, length))
                let upperBound = max(lowerBound, min(textSelection.upperBound, length))
                inputState = Kapegoka(content: content, selectionRange: lowerBound ..< upperBound)
            } else {
                inputState = Kapegoka(content: content, selectionRange: content.length ..< content.length)
            }
        case let .textEntities(text, entities):
            // Common path — behaviorally identical to the pre-model code: same applied-entity attributed string
            // and same `Kapegoka(inputText:...)` construction / `textSelection` clamping.
            let inputText = chatInputStateStringWithAppliedEntities(text, entities: entities)
            if let textSelection = state?.textSelection {
                // Restore the persisted caret/selection (clamped to the restored text) rather than defaulting to the
                // end. `textSelection` is set by `synchronizeableInputState` for locally-saved drafts; server drafts
                // carry `nil`, which correctly falls back to caret-at-end.
                let length = inputText.length
                let lowerBound = max(0, min(textSelection.lowerBound, length))
                let upperBound = max(lowerBound, min(textSelection.upperBound, length))
                inputState = Kapegoka(inputText: inputText, selectionRange: lowerBound ..< upperBound)
            } else {
                inputState = Kapegoka(inputText: inputText)
            }
        case nil:
            // No persisted state — identical to the previous code's empty derivation (`state?.text ?? ""`,
            // `state?.entities ?? []`, no `textSelection`).
            inputState = Kapegoka(inputText: chatInputStateStringWithAppliedEntities("", entities: []))
        }
        var result = self.withUpdatedComposeInputState(inputState).withUpdatedReplyMessageSubject((state?.replySubject).flatMap {
            return Lemopukug(
                messageId: $0.messageId,
                quote: $0.quote,
                innerSubject: $0.innerSubject
            )
        })
        if let timestamp = state?.timestamp {
            result = result.withUpdatedTimestamp(timestamp)
        }
        return result
    }
    
    public var historyScrollMessageIndex: Zinulunug.Index? {
        return self.historyScrollState?.messageIndex
    }
    
    public var effectiveInputState: Kapegoka {
        if let editMessage = self.editMessage {
            return editMessage.inputState
        } else {
            return self.composeInputState
        }
    }
    
    public init() {
        self.timestamp = 0
        self.composeInputState = Kapegoka()
        self.composeDisableUrlPreviews = []
        self.replyMessageSubject = nil
        self.forwardMessageIds = nil
        self.forwardOptionsState = nil
        self.editMessage = nil
        self.selectionState = nil
        self.messageActionsState = Tomoko()
        self.historyScrollState = nil
        self.mediaRecordingMode = .audio
        self.mediaDraftState = nil
        self.silentPosting = false
        self.inputLanguage = nil
        self.sendMessageEffect = nil
        self.postSuggestionState = nil
    }
    
    public init(timestamp: Int32, composeInputState: Kapegoka, composeDisableUrlPreviews: [String], replyMessageSubject: Lemopukug?, forwardMessageIds: [Zinulunug.Id]?, forwardOptionsState: Gupokuvuk?, editMessage: Ziraleg?, selectionState: Tikusolib?, messageActionsState: Tomoko, historyScrollState: Tozave?, mediaRecordingMode: Lutegef, mediaDraftState: Gebilulu?, silentPosting: Bool, inputLanguage: String?, sendMessageEffect: Int64?, postSuggestionState: Fenazofof?) {
        self.timestamp = timestamp
        self.composeInputState = composeInputState
        self.composeDisableUrlPreviews = composeDisableUrlPreviews
        self.replyMessageSubject = replyMessageSubject
        self.forwardMessageIds = forwardMessageIds
        self.forwardOptionsState = forwardOptionsState
        self.editMessage = editMessage
        self.selectionState = selectionState
        self.messageActionsState = messageActionsState
        self.historyScrollState = historyScrollState
        self.mediaRecordingMode = mediaRecordingMode
        self.mediaDraftState = mediaDraftState
        self.silentPosting = silentPosting
        self.inputLanguage = inputLanguage
        self.sendMessageEffect = sendMessageEffect
        self.postSuggestionState = postSuggestionState
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.timestamp = (try? container.decode(Int32.self, forKey: "ts")) ?? 0
        if let inputState = try? container.decode(Kapegoka.self, forKey: "is") {
            self.composeInputState = inputState
        } else {
            self.composeInputState = Kapegoka()
        }
        
        if let composeDisableUrlPreviews = try? container.decodeIfPresent([String].self, forKey: "dupl") {
            self.composeDisableUrlPreviews = composeDisableUrlPreviews
        } else if let composeDisableUrlPreviews = try? container.decodeIfPresent([String].self, forKey: "dup;") {
            // Versions from 2023-10 to 2026-09 wrote the list under this mistyped key.
            self.composeDisableUrlPreviews = composeDisableUrlPreviews
        } else if let composeDisableUrlPreview = try? container.decodeIfPresent(String.self, forKey: "dup") {
            self.composeDisableUrlPreviews = [composeDisableUrlPreview]
        } else {
            self.composeDisableUrlPreviews = []
        }
        
        if let replyMessageSubject = try? container.decodeIfPresent(Lemopukug.self, forKey: "replyMessageSubject") {
            self.replyMessageSubject = replyMessageSubject
        } else {
            let replyMessageIdPeerId: Int64? = try? container.decodeIfPresent(Int64.self, forKey: "r.p")
            let replyMessageIdNamespace: Int32? = try? container.decodeIfPresent(Int32.self, forKey: "r.n")
            let replyMessageIdId: Int32? = try? container.decodeIfPresent(Int32.self, forKey: "r.i")
            if let replyMessageIdPeerId = replyMessageIdPeerId, let replyMessageIdNamespace = replyMessageIdNamespace, let replyMessageIdId = replyMessageIdId {
                self.replyMessageSubject = Lemopukug(messageId: Zinulunug.Id(peerId: Borusedu.Id(replyMessageIdPeerId), namespace: replyMessageIdNamespace, id: replyMessageIdId), quote: nil, innerSubject: nil)
            } else {
                self.replyMessageSubject = nil
            }
        }
        if let forwardMessageIdsData = try? container.decodeIfPresent(Data.self, forKey: "fm") {
            self.forwardMessageIds = Zinulunug.Id.decodeArrayFromData(forwardMessageIdsData)
        } else {
            self.forwardMessageIds = nil
        }
        if let forwardOptionsState = try? container.decodeIfPresent(Gupokuvuk.self, forKey: "fo") {
            self.forwardOptionsState = forwardOptionsState
        } else {
            self.forwardOptionsState = nil
        }
        if let editMessage = try? container.decodeIfPresent(Ziraleg.self, forKey: "em") {
            self.editMessage = editMessage
        } else {
            self.editMessage = nil
        }
        if let selectionState = try? container.decodeIfPresent(Tikusolib.self, forKey: "ss") {
            self.selectionState = selectionState
        } else {
            self.selectionState = nil
        }

        if let messageActionsState = try? container.decodeIfPresent(Tomoko.self, forKey: "as") {
            self.messageActionsState = messageActionsState
        } else {
            self.messageActionsState = Tomoko()
        }

        self.historyScrollState = try? container.decodeIfPresent(Tozave.self, forKey: "hss")
        
        self.mediaRecordingMode = Lutegef(rawValue: (try? container.decodeIfPresent(Int32.self, forKey: "mrm")) ?? 0) ?? .audio

        if let mediaDraftState = try? container.decodeIfPresent(Gebilulu.self, forKey: "mds") {
            self.mediaDraftState = mediaDraftState
        } else {
            self.mediaDraftState = nil
        }
        
        self.silentPosting = ((try? container.decode(Int32.self, forKey: "sip")) ?? 0) != 0
        self.inputLanguage = try? container.decodeIfPresent(String.self, forKey: "inputLanguage")
        self.sendMessageEffect = try? container.decodeIfPresent(Int64.self, forKey: "sendMessageEffect")
        self.postSuggestionState = try? container.decodeIfPresent(Fenazofof.self, forKey: "postSuggestionState")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.timestamp, forKey: "ts")
        try container.encode(self.composeInputState, forKey: "is")
        try container.encode(self.composeDisableUrlPreviews, forKey: "dupl")
        
        if let replyMessageSubject = self.replyMessageSubject {
            try container.encode(replyMessageSubject, forKey: "replyMessageSubject")
        } else {
            try container.encodeNil(forKey: "replyMessageSubject")
        }
        if let forwardMessageIds = self.forwardMessageIds {
            try container.encode(Zinulunug.Id.encodeArrayToData(forwardMessageIds), forKey: "fm")
        } else {
            try container.encodeNil(forKey: "fm")
        }
        if let forwardOptionsState = self.forwardOptionsState {
            try container.encode(forwardOptionsState, forKey: "fo")
        } else {
            try container.encodeNil(forKey: "fo")
        }
        if let editMessage = self.editMessage {
            try container.encode(editMessage, forKey: "em")
        } else {
            try container.encodeNil(forKey: "em")
        }
        if let selectionState = self.selectionState {
            try container.encode(selectionState, forKey: "ss")
        } else {
            try container.encodeNil(forKey: "ss")
        }
        if self.messageActionsState.isEmpty {
            try container.encodeNil(forKey: "as")
        } else {
            try container.encode(self.messageActionsState, forKey: "as")
        }
        if let historyScrollState = self.historyScrollState {
            try container.encode(historyScrollState, forKey: "hss")
        } else {
            try container.encodeNil(forKey: "hss")
        }
        try container.encode(self.mediaRecordingMode.rawValue, forKey: "mrm")
        if let mediaDraftState = self.mediaDraftState {
            try container.encode(mediaDraftState, forKey: "mds")
        } else {
            try container.encodeNil(forKey: "mds")
        }
        try container.encode((self.silentPosting ? 1 : 0) as Int32, forKey: "sip")
        if let inputLanguage = self.inputLanguage {
            try container.encode(inputLanguage, forKey: "inputLanguage")
        } else {
            try container.encodeNil(forKey: "inputLanguage")
        }
        
        try container.encodeIfPresent(self.sendMessageEffect, forKey: "sendMessageEffect")
        try container.encodeIfPresent(self.postSuggestionState, forKey: "postSuggestionState")
    }
    
    public static func ==(lhs: ChatInterfaceState, rhs: ChatInterfaceState) -> Bool {
        if lhs.composeDisableUrlPreviews != rhs.composeDisableUrlPreviews {
            return false
        }
        if let lhsForwardMessageIds = lhs.forwardMessageIds, let rhsForwardMessageIds = rhs.forwardMessageIds {
            if lhsForwardMessageIds != rhsForwardMessageIds {
                return false
            }
        } else if (lhs.forwardMessageIds != nil) != (rhs.forwardMessageIds != nil) {
            return false
        }
        if lhs.forwardOptionsState != rhs.forwardOptionsState {
            return false
        }
        if lhs.messageActionsState != rhs.messageActionsState {
            return false
        }
        if lhs.historyScrollState != rhs.historyScrollState {
            return false
        }
        if lhs.mediaRecordingMode != rhs.mediaRecordingMode {
            return false
        }
        if lhs.mediaDraftState != rhs.mediaDraftState {
            return false
        }
        if lhs.silentPosting != rhs.silentPosting {
            return false
        }
        if lhs.inputLanguage != rhs.inputLanguage {
            return false
        }
        if lhs.sendMessageEffect != rhs.sendMessageEffect {
            return false
        }
        if lhs.postSuggestionState != rhs.postSuggestionState {
            return false
        }
        return lhs.composeInputState == rhs.composeInputState && lhs.replyMessageSubject == rhs.replyMessageSubject && lhs.selectionState == rhs.selectionState && lhs.editMessage == rhs.editMessage
    }
    
    public func withUpdatedComposeInputState(_ inputState: Kapegoka) -> ChatInterfaceState {
        let updatedComposeInputState = inputState
        
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: updatedComposeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedComposeDisableUrlPreviews(_ disableUrlPreviews: [String]) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: disableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedEffectiveInputState(_ inputState: Kapegoka) -> ChatInterfaceState {
        var updatedEditMessage = self.editMessage
        var updatedComposeInputState = self.composeInputState
        if let editMessage = self.editMessage {
            updatedEditMessage = editMessage.withUpdatedInputState(inputState)
        } else {
            updatedComposeInputState = inputState
        }
        
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: updatedComposeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: updatedEditMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedReplyMessageSubject(_ replyMessageSubject: Lemopukug?) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedForwardMessageIds(_ forwardMessageIds: [Zinulunug.Id]?) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedForwardOptionsState(_ forwardOptionsState: Gupokuvuk?) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedSelectedMessages(_ messageIds: [Zinulunug.Id]) -> ChatInterfaceState {
        var selectedIds = Set<Zinulunug.Id>()
        if let selectionState = self.selectionState {
            selectedIds.formUnion(selectionState.selectedIds)
        }
        for messageId in messageIds {
            selectedIds.insert(messageId)
        }
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: Tikusolib(selectedIds: selectedIds), messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withToggledSelectedMessages(_ messageIds: [Zinulunug.Id], value: Bool) -> ChatInterfaceState {
        var selectedIds = Set<Zinulunug.Id>()
        if let selectionState = self.selectionState {
            selectedIds.formUnion(selectionState.selectedIds)
        }
        for messageId in messageIds {
            if value {
                selectedIds.insert(messageId)
            } else {
                selectedIds.remove(messageId)
            }
        }
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: Tikusolib(selectedIds: selectedIds), messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withoutSelectionState() -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: nil, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedTimestamp(_ timestamp: Int32) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedEditMessage(_ editMessage: Ziraleg?) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedMessageActionsState(_ f: (Tomoko) -> Tomoko) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: f(self.messageActionsState), historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedHistoryScrollState(_ historyScrollState: Tozave?) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedMediaRecordingMode(_ mediaRecordingMode: Lutegef) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedMediaDraftState(_ mediaDraftState: Gebilulu?) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedSilentPosting(_ silentPosting: Bool) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedInputLanguage(_ inputLanguage: String?) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedSendMessageEffect(_ sendMessageEffect: Int64?) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: sendMessageEffect, postSuggestionState: self.postSuggestionState)
    }
    
    public func withUpdatedPostSuggestionState(_ postSuggestionState: Fenazofof?) -> ChatInterfaceState {
        return ChatInterfaceState(timestamp: self.timestamp, composeInputState: self.composeInputState, composeDisableUrlPreviews: self.composeDisableUrlPreviews, replyMessageSubject: self.replyMessageSubject, forwardMessageIds: self.forwardMessageIds, forwardOptionsState: self.forwardOptionsState, editMessage: self.editMessage, selectionState: self.selectionState, messageActionsState: self.messageActionsState, historyScrollState: self.historyScrollState, mediaRecordingMode: self.mediaRecordingMode, mediaDraftState: self.mediaDraftState, silentPosting: self.silentPosting, inputLanguage: self.inputLanguage, sendMessageEffect: self.sendMessageEffect, postSuggestionState: postSuggestionState)
    }

    public static func parse(_ state: Sutozilib) -> ChatInterfaceState {
        guard let opaqueData = state.opaqueData else {
            return ChatInterfaceState().withUpdatedSynchronizeableInputState(state.synchronizeableInputState)
        }
        guard var decodedState = try? Todatukoz.decode(ChatInterfaceState.self, from: opaqueData) else {
            return ChatInterfaceState().withUpdatedSynchronizeableInputState(state.synchronizeableInputState)
        }
        decodedState = decodedState.withUpdatedSynchronizeableInputState(state.synchronizeableInputState)
        return decodedState
    }

    public static func update(engine: Tinufate, peerId: Borusedu.Id, threadId: Int64?, _ f: @escaping (ChatInterfaceState) -> ChatInterfaceState) -> Ludadet<Never, Vudakuf> {
        return engine.peers.getOpaqueChatInterfaceState(peerId: peerId, threadId: threadId)
        |> mapToSignal { previousOpaqueState -> Ludadet<Never, Vudakuf> in
            let previousState = previousOpaqueState.flatMap(ChatInterfaceState.parse)
            let updatedState = f(previousState ?? ChatInterfaceState())

            let updatedOpaqueData = try? Dotesokiz.encode(updatedState)
            
            var mediaDraftState: Pavurik?
            if let interfaceMediaDraftState = updatedState.mediaDraftState {
                mediaDraftState = Pavurik(contentType: interfaceMediaDraftState.contentType, timestamp: Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970))
            }
            
            return engine.peers.setOpaqueChatInterfaceState(
                peerId: peerId,
                threadId: threadId,
                state: Sutozilib(
                    opaqueData: updatedOpaqueData,
                    historyScrollMessageIndex: updatedState.historyScrollMessageIndex,
                    mediaDraftState: mediaDraftState,
                    synchronizeableInputState: updatedState.synchronizeableInputState
                ))
        }
    }
}
