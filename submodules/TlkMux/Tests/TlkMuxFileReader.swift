import Foundation

/// A small ISO BMFF reader for the tests: the top-level boxes and, per track, the sample tables read back into
/// samples (offset, size, DTS, PTS, keyframe) and the edit list.
struct TlkMuxFileReader {
    struct Box {
        let type: String
        let offset: Int
        let size: Int
        let headerSize: Int

        var payloadRange: Range<Int> {
            return (self.offset + self.headerSize) ..< (self.offset + self.size)
        }
    }

    struct Sample: Equatable {
        let offset: Int
        let size: Int
        let dts: Int64
        let pts: Int64
        let isKeyframe: Bool
    }

    struct EditEntry: Equatable {
        let duration: Int64
        let mediaTime: Int64
    }

    struct Track {
        let handler: String
        let timescale: Int64
        let mediaDuration: Int64
        let trackDuration: Int64
        let sampleEntry: String
        let sampleEntryPayload: Data
        let edits: [EditEntry]
        let samples: [Sample]
        let chunkCount: Int
        let stscEntries: Int
    }

    let data: Data

    init(data: Data) {
        self.data = data
    }

    func u8(_ offset: Int) -> UInt8 {
        return self.data[self.data.startIndex + offset]
    }

    func u16(_ offset: Int) -> UInt16 {
        return (UInt16(self.u8(offset)) << 8) | UInt16(self.u8(offset + 1))
    }

    func u32(_ offset: Int) -> UInt32 {
        return (UInt32(self.u16(offset)) << 16) | UInt32(self.u16(offset + 2))
    }

    func u64(_ offset: Int) -> UInt64 {
        return (UInt64(self.u32(offset)) << 32) | UInt64(self.u32(offset + 4))
    }

    func fourCC(_ offset: Int) -> String {
        return String(decoding: self.data[(self.data.startIndex + offset) ..< (self.data.startIndex + offset + 4)], as: UTF8.self)
    }

    func boxes(in range: Range<Int>) -> [Box] {
        var result: [Box] = []
        var offset = range.lowerBound
        while offset + 8 <= range.upperBound {
            var size = Int(self.u32(offset))
            let type = self.fourCC(offset + 4)
            var headerSize = 8
            if size == 1 {
                size = Int(self.u64(offset + 8))
                headerSize = 16
            } else if size == 0 {
                size = range.upperBound - offset
            }
            if size < headerSize || offset + size > range.upperBound {
                break
            }
            result.append(Box(type: type, offset: offset, size: size, headerSize: headerSize))
            offset += size
        }
        return result
    }

    var topLevel: [Box] {
        return self.boxes(in: 0 ..< self.data.count)
    }

    func child(_ type: String, of box: Box) -> Box? {
        return self.boxes(in: box.payloadRange).first(where: { $0.type == type })
    }

    func path(_ types: [String], from box: Box) -> Box? {
        var current = box
        for type in types {
            guard let next = self.child(type, of: current) else {
                return nil
            }
            current = next
        }
        return current
    }

    var movie: Box? {
        return self.topLevel.first(where: { $0.type == "moov" })
    }

    var tracks: [Track] {
        guard let movie = self.movie else {
            return []
        }
        return self.boxes(in: movie.payloadRange).filter { $0.type == "trak" }.compactMap(self.track)
    }

    var movieDuration: Int64 {
        guard let movie = self.movie, let header = self.child("mvhd", of: movie) else {
            return -1
        }
        let start = header.payloadRange.lowerBound
        if self.u8(start) == 1 {
            return Int64(self.u64(start + 4 + 16 + 4))
        }
        return Int64(self.u32(start + 4 + 8 + 4))
    }

    private func track(_ trak: Box) -> Track? {
        guard let trackHeader = self.child("tkhd", of: trak), let mediaHeader = self.path(["mdia", "mdhd"], from: trak), let handler = self.path(["mdia", "hdlr"], from: trak), let table = self.path(["mdia", "minf", "stbl"], from: trak) else {
            return nil
        }
        let tkhd = trackHeader.payloadRange.lowerBound
        let trackDuration = self.u8(tkhd) == 1 ? Int64(self.u64(tkhd + 4 + 16 + 8)) : Int64(self.u32(tkhd + 4 + 8 + 8))
        let mdhd = mediaHeader.payloadRange.lowerBound
        let timescale: Int64
        let mediaDuration: Int64
        if self.u8(mdhd) == 1 {
            timescale = Int64(self.u32(mdhd + 4 + 16))
            mediaDuration = Int64(self.u64(mdhd + 4 + 20))
        } else {
            timescale = Int64(self.u32(mdhd + 4 + 8))
            mediaDuration = Int64(self.u32(mdhd + 4 + 12))
        }
        let handlerType = self.fourCC(handler.payloadRange.lowerBound + 8)

        var edits: [EditEntry] = []
        if let list = self.path(["edts", "elst"], from: trak) {
            let start = list.payloadRange.lowerBound
            let wide = self.u8(start) == 1
            let count = Int(self.u32(start + 4))
            var offset = start + 8
            for _ in 0 ..< count {
                if wide {
                    edits.append(EditEntry(duration: Int64(self.u64(offset)), mediaTime: Int64(bitPattern: self.u64(offset + 8))))
                    offset += 20
                } else {
                    edits.append(EditEntry(duration: Int64(self.u32(offset)), mediaTime: Int64(Int32(bitPattern: self.u32(offset + 4)))))
                    offset += 12
                }
            }
        }

        guard let description = self.child("stsd", of: table) else {
            return nil
        }
        let entry = self.boxes(in: (description.payloadRange.lowerBound + 8) ..< description.payloadRange.upperBound)[0]

        var deltas: [Int64] = []
        if let stts = self.child("stts", of: table) {
            let start = stts.payloadRange.lowerBound
            for index in 0 ..< Int(self.u32(start + 4)) {
                let count = Int(self.u32(start + 8 + index * 8))
                let delta = Int64(self.u32(start + 12 + index * 8))
                deltas.append(contentsOf: [Int64](repeating: delta, count: count))
            }
        }
        var offsets: [Int64] = []
        if let ctts = self.child("ctts", of: table) {
            let start = ctts.payloadRange.lowerBound
            for index in 0 ..< Int(self.u32(start + 4)) {
                let count = Int(self.u32(start + 8 + index * 8))
                let offset = Int64(Int32(bitPattern: self.u32(start + 12 + index * 8)))
                offsets.append(contentsOf: [Int64](repeating: offset, count: count))
            }
        }
        var sizes: [Int] = []
        if let stsz = self.child("stsz", of: table) {
            let start = stsz.payloadRange.lowerBound
            for index in 0 ..< Int(self.u32(start + 8)) {
                sizes.append(Int(self.u32(start + 12 + index * 4)))
            }
        }
        var sync: Set<Int>?
        if let stss = self.child("stss", of: table) {
            let start = stss.payloadRange.lowerBound
            var set = Set<Int>()
            for index in 0 ..< Int(self.u32(start + 4)) {
                set.insert(Int(self.u32(start + 8 + index * 4)) - 1)
            }
            sync = set
        }
        var chunkOffsets: [Int] = []
        if let stco = self.child("stco", of: table) {
            let start = stco.payloadRange.lowerBound
            for index in 0 ..< Int(self.u32(start + 4)) {
                chunkOffsets.append(Int(self.u32(start + 8 + index * 4)))
            }
        } else if let co64 = self.child("co64", of: table) {
            let start = co64.payloadRange.lowerBound
            for index in 0 ..< Int(self.u32(start + 4)) {
                chunkOffsets.append(Int(self.u64(start + 8 + index * 8)))
            }
        }
        var chunkCounts: [Int] = []
        var stscEntries = 0
        if let stsc = self.child("stsc", of: table) {
            let start = stsc.payloadRange.lowerBound
            stscEntries = Int(self.u32(start + 4))
            var entries: [(first: Int, count: Int)] = []
            for index in 0 ..< stscEntries {
                entries.append((Int(self.u32(start + 8 + index * 12)), Int(self.u32(start + 12 + index * 12))))
            }
            for chunk in 1 ... max(1, chunkOffsets.count) where !chunkOffsets.isEmpty {
                let entry = entries.last(where: { $0.first <= chunk })
                chunkCounts.append(entry?.count ?? 0)
            }
        }

        var samples: [Sample] = []
        var sampleIndex = 0
        var dts: Int64 = 0
        for (chunk, chunkOffset) in chunkOffsets.enumerated() {
            var offset = chunkOffset
            for _ in 0 ..< chunkCounts[chunk] where sampleIndex < sizes.count {
                let compositionOffset = sampleIndex < offsets.count ? offsets[sampleIndex] : 0
                samples.append(Sample(offset: offset, size: sizes[sampleIndex], dts: dts, pts: dts + compositionOffset, isKeyframe: sync?.contains(sampleIndex) ?? true))
                offset += sizes[sampleIndex]
                dts += sampleIndex < deltas.count ? deltas[sampleIndex] : 0
                sampleIndex += 1
            }
        }

        return Track(
            handler: handlerType,
            timescale: timescale,
            mediaDuration: mediaDuration,
            trackDuration: trackDuration,
            sampleEntry: entry.type,
            sampleEntryPayload: self.data.subdata(in: (self.data.startIndex + entry.payloadRange.lowerBound) ..< (self.data.startIndex + entry.payloadRange.upperBound)),
            edits: edits,
            samples: samples,
            chunkCount: chunkOffsets.count,
            stscEntries: stscEntries
        )
    }
}
