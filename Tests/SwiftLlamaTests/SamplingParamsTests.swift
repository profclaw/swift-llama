import Testing
@testable import SwiftLlama

@Suite("SamplingParams")
struct SamplingParamsTests {
    @Test("Default values")
    func defaults() {
        let params = SamplingParams()
        #expect(params.temperature == 0.7)
        #expect(params.topP == 0.9)
        #expect(params.topK == 40)
        #expect(params.repeatPenalty == 1.1)
        #expect(params.maxTokens == 2048)
    }

    @Test("Greedy preset has zero temperature")
    func greedy() {
        let params = SamplingParams.greedy
        #expect(params.temperature == 0.0)
    }

    @Test("Creative preset")
    func creative() {
        let params = SamplingParams.creative
        #expect(params.temperature == 1.0)
        #expect(params.topP == 0.95)
    }

    @Test("Balanced preset")
    func balanced() {
        let params = SamplingParams.balanced
        #expect(params.temperature == 0.7)
        #expect(params.topP == 0.9)
    }
}
