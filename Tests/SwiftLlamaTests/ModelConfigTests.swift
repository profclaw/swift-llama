import Foundation
import Testing
@testable import SwiftLlama

@Suite("ModelConfig")
struct ModelConfigTests {
    @Test("Default config values")
    func defaults() {
        let config = ModelConfig()
        #expect(config.contextSize == 4096)
        #expect(config.batchSize == 512)
        #expect(config.gpuLayers == .all)
    }

    @Test("GPU layers count")
    func gpuLayersCount() {
        let config = ModelConfig(gpuLayers: .count(20))
        if case .count(let n) = config.gpuLayers {
            #expect(n == 20)
        } else {
            Issue.record("Expected .count(20)")
        }
    }

    @Test("Thread count capped at processor count")
    func threadCap() {
        let config = ModelConfig(threads: 128)
        #expect(config.effectiveThreads <= ProcessInfo.processInfo.processorCount)
        #expect(config.effectiveThreads >= 1)
    }
}
