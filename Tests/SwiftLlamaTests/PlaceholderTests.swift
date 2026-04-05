import Testing

@Suite("SwiftLlama")
struct SwiftLlamaTests {
    @Test("Package builds")
    func packageBuilds() {
        #expect(true)
    }
}
