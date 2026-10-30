@testable import FitnessTimer
import Foundation
import Testing

struct SoundAssetTests {
    @Test(arguments: SoundAsset.allCases)
    func bundledSoundsAreValidPCM(asset: SoundAsset) throws {
        let data = try Data(contentsOf: asset.url)
        try #require(data.count > 44)
        #expect(String(data: data.prefix(4), encoding: .ascii) == "RIFF")
        #expect(String(data: data[8 ..< 12], encoding: .ascii) == "WAVE")
        #expect(data.count > 44)
        let samples = stride(from: 44, to: data.count - 1, by: 2).map {
            Int16(bitPattern: UInt16(data[$0]) | UInt16(data[$0 + 1]) << 8)
        }
        #expect(samples.contains { $0 != 0 })
        #expect(data.count < 50000)
    }
}
