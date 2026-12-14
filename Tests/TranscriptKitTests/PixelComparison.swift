import Foundation
import Testing

/// Count channels outside the two-level rounding tolerance. The pixel tests
/// compare hundreds of full frames. In a debug build a per-byte zip/filter
/// over even identical pixels can occupy the test executor for minutes.
func differingPixelBytes(_ actual: [UInt8], _ expected: [UInt8]) -> Int {
    let count = min(actual.count, expected.count)
    var differences = abs(actual.count - expected.count)
    guard count > 0 else { return differences }
    actual.withUnsafeBufferPointer { a in
        expected.withUnsafeBufferPointer { b in
            let size = 4096
            for start in stride(from: 0, to: count, by: size) {
                let end = min(start + size, count)
                if memcmp(a.baseAddress! + start, b.baseAddress! + start, end - start) == 0 { continue }
                for i in start..<end {
                    if abs(Int(a[i]) - Int(b[i])) > 2 { differences += 1 }
                }
            }
        }
    }
    return differences
}

@Test func pixelComparisonChecksBothSidesOfChunkBoundariesAndTheLastByte() {
    let reference = [UInt8](repeating: 100, count: 8193)
    var changed = reference
    #expect(differingPixelBytes([], []) == 0)
    #expect(differingPixelBytes(reference, changed) == 0)
    changed[0] = 102
    changed[4095] = 97
    changed[4096] = 103
    changed[8192] = 255
    #expect(differingPixelBytes(reference, changed) == 3)
    #expect(differingPixelBytes(changed, reference) == 3)
    #expect(differingPixelBytes([1], [1, 2]) == 1)
}
