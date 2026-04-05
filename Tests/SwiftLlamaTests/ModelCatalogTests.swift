import Testing
@testable import SwiftLlama

@Suite("ModelCatalog")
struct ModelCatalogTests {
    @Test("All models have unique IDs")
    func uniqueIDs() {
        let ids = ModelCatalog.all.map(\.id)
        #expect(Set(ids).count == ids.count, "Duplicate model IDs found")
    }

    @Test("All models have non-empty names")
    func nonEmptyNames() {
        for model in ModelCatalog.all {
            #expect(!model.name.isEmpty, "Model \(model.id) has empty name")
        }
    }

    @Test("All models have valid size")
    func validSizes() {
        for model in ModelCatalog.all {
            #expect(model.sizeBytes > 0, "Model \(model.id) has invalid size")
        }
    }

    @Test("Recommended models are non-empty")
    func recommendedNotEmpty() {
        #expect(!ModelCatalog.recommended.isEmpty)
    }

    @Test("Can find by family")
    func findByFamily() {
        let gemmaModels = ModelCatalog.models(for: .gemma)
        #expect(!gemmaModels.isEmpty)
        for model in gemmaModels {
            #expect(model.family == .gemma)
        }
    }

    @Test("Size description formats correctly")
    func sizeDescription() {
        let model = ModelCatalog.all.first!
        #expect(model.sizeDescription.contains("GB"))
    }
}
