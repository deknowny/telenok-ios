import Foundation
import ScenariosLegacy
import ScenariosV2

func now() -> UInt64 {
    return DispatchTime.now().uptimeNanoseconds
}

func mallocInUse() -> Int {
    var stats = malloc_statistics_t()
    malloc_zone_statistics(nil, &stats)
    return Int(stats.size_in_use)
}

let arguments = CommandLine.arguments
let scale = arguments.firstIndex(of: "--scale").flatMap { Int(arguments[$0 + 1]) } ?? 1
let repetitions = arguments.firstIndex(of: "--reps").flatMap { Int(arguments[$0 + 1]) } ?? 7
let filter = arguments.firstIndex(of: "--filter").map { arguments[$0 + 1] }

struct BenchWorkload {
    let name: String
    let operations: Int
    let run: () -> Void
}

let legacyWorkloads = ScenariosLegacy.workloads(scale: scale).map { BenchWorkload(name: $0.name, operations: $0.operations, run: $0.run) }
let v2Workloads = ScenariosV2.workloads(scale: scale).map { BenchWorkload(name: $0.name, operations: $0.operations, run: $0.run) }

func pad(_ string: String, _ width: Int) -> String {
    if string.count >= width {
        return string
    }
    return string + String(repeating: " ", count: width - string.count)
}

func lpad(_ string: String, _ width: Int) -> String {
    if string.count >= width {
        return string
    }
    return String(repeating: " ", count: width - string.count) + string
}

func median(_ values: [Double]) -> Double {
    let sorted = values.sorted()
    return sorted[sorted.count / 2]
}

func runOnMain(_ f: @escaping () -> Void) {
    let done = DispatchSemaphore(value: 0)
    DispatchQueue.main.async {
        f()
        done.signal()
    }
    done.wait()
}

DispatchQueue.global(qos: .userInitiated).async {
    print(pad("workload", 52) + lpad("legacy ns/op", 14) + lpad("v2 ns/op", 12) + lpad("speedup", 10))
    var ratios: [Double] = []
    for index in 0 ..< legacyWorkloads.count {
        let legacy = legacyWorkloads[index]
        let v2 = v2Workloads[index]
        precondition(legacy.name == v2.name, file: #fileID)
        if let filter = filter, !legacy.name.contains(filter) {
            continue
        }
        let onMain = legacy.name.contains("(main)")
        var legacyTimes: [Double] = []
        var v2Times: [Double] = []
        for repetition in 0 ..< repetitions + 1 {
            for (workload, isLegacy) in (repetition % 2 == 0 ? [(legacy, true), (v2, false)] : [(v2, false), (legacy, true)]) {
                let start = now()
                if onMain {
                    runOnMain(workload.run)
                } else {
                    autoreleasepool {
                        workload.run()
                    }
                }
                let elapsed = Double(now() - start) / Double(workload.operations)
                if repetition == 0 {
                    continue
                }
                if isLegacy {
                    legacyTimes.append(elapsed)
                } else {
                    v2Times.append(elapsed)
                }
            }
        }
        let l = median(legacyTimes)
        let r = median(v2Times)
        ratios.append(l / r)
        print(pad(legacy.name, 52) + lpad(String(format: "%.1f", l), 14) + lpad(String(format: "%.1f", r), 12) + lpad(String(format: "%.2fx", l / r), 10))
    }
    if !ratios.isEmpty {
        let geomean = exp(ratios.map { log($0) }.reduce(0, +) / Double(ratios.count))
        print(String(format: tlkLit("ndayogma5rtajnjcw2plbdaz4kgbu3fhhpbezfvcrruuftq"), geomean))
    }

    if filter == nil || filter == "memory" {
        print("")
        print(pad(tlkLit("3cxys6jaihrd5ccop4ihobzthhq2qolsev2d3aexxzdsz3mzumzp2ivet73tgsrvh7w4vumy"), 52) + lpad("legacy", 14) + lpad("v2", 12) + lpad("saved", 10))
        let legacyMemory = ScenariosLegacy.memoryWorkloads()
        let v2Memory = ScenariosV2.memoryWorkloads()
        for index in 0 ..< legacyMemory.count {
            let (name, count, makeLegacy) = legacyMemory[index]
            let (_, _, makeV2) = v2Memory[index]
            var results: [Double] = []
            for make in [makeLegacy, makeV2] {
                var samples: [Double] = []
                for _ in 0 ..< 3 {
                    let before = mallocInUse()
                    let objects = make(count)
                    let after = mallocInUse()
                    samples.append(Double(after - before) / Double(count))
                    withExtendedLifetime(objects, {})
                }
                results.append(median(samples))
            }
            print(pad(name, 52) + lpad(String(format: "%.0f", results[0]), 14) + lpad(String(format: "%.0f", results[1]), 12) + lpad(String(format: "%.0f%%", (1.0 - results[1] / results[0]) * 100.0), 10))
        }
    }
    exit(0)
}

dispatchMain()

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
