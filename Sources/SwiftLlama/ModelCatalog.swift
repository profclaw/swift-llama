public enum ModelCatalog {
    public static let all: [ModelInfo] = [
        ModelInfo(
            id: "gemma-4-e2b-q4km",
            name: "Gemma 4 E2B Instruct",
            family: .gemma,
            quantization: "Q4_K_M",
            sizeBytes: 2_900_000_000,
            sha256: "",
            source: .huggingFace(repo: "unsloth/gemma-4-E2B-it-GGUF", file: "gemma-4-E2B-it-Q4_K_M.gguf"),
            chatTemplate: .gemma,
            recommendedConfig: ModelConfig(contextSize: 8192, gpuLayers: .all)
        ),
        ModelInfo(
            id: "gemma-4-e4b-q4km",
            name: "Gemma 4 E4B Instruct",
            family: .gemma,
            quantization: "Q4_K_M",
            sizeBytes: 5_400_000_000,
            sha256: "",
            source: .huggingFace(repo: "unsloth/gemma-4-E4B-it-GGUF", file: "gemma-4-E4B-it-Q4_K_M.gguf"),
            chatTemplate: .gemma,
            recommendedConfig: ModelConfig(contextSize: 8192, gpuLayers: .all)
        ),
        ModelInfo(
            id: "llama-3.2-3b-q4km",
            name: "Llama 3.2 3B Instruct",
            family: .llama,
            quantization: "Q4_K_M",
            sizeBytes: 2_020_000_000,
            sha256: "",
            source: .huggingFace(repo: "bartowski/Llama-3.2-3B-Instruct-GGUF", file: "Llama-3.2-3B-Instruct-Q4_K_M.gguf"),
            chatTemplate: .llama3,
            recommendedConfig: ModelConfig(contextSize: 4096, gpuLayers: .all)
        ),
        ModelInfo(
            id: "mistral-7b-v03-q4km",
            name: "Mistral 7B Instruct v0.3",
            family: .mistral,
            quantization: "Q4_K_M",
            sizeBytes: 4_370_000_000,
            sha256: "",
            source: .huggingFace(repo: "bartowski/Mistral-7B-Instruct-v0.3-GGUF", file: "Mistral-7B-Instruct-v0.3-Q4_K_M.gguf"),
            chatTemplate: .mistral,
            recommendedConfig: ModelConfig(contextSize: 4096, gpuLayers: .all)
        ),
        ModelInfo(
            id: "phi-3.5-mini-q4km",
            name: "Phi-3.5 Mini Instruct",
            family: .phi,
            quantization: "Q4_K_M",
            sizeBytes: 2_390_000_000,
            sha256: "",
            source: .huggingFace(repo: "bartowski/Phi-3.5-mini-instruct-GGUF", file: "Phi-3.5-mini-instruct-Q4_K_M.gguf"),
            chatTemplate: .chatML,
            recommendedConfig: ModelConfig(contextSize: 4096, gpuLayers: .all)
        ),
        ModelInfo(
            id: "qwen-2.5-3b-q4km",
            name: "Qwen 2.5 3B Instruct",
            family: .qwen,
            quantization: "Q4_K_M",
            sizeBytes: 2_060_000_000,
            sha256: "",
            source: .huggingFace(repo: "Qwen/Qwen2.5-3B-Instruct-GGUF", file: "qwen2.5-3b-instruct-q4_k_m.gguf"),
            chatTemplate: .chatML,
            recommendedConfig: ModelConfig(contextSize: 4096, gpuLayers: .all)
        ),
    ]

    public static let recommended: [ModelInfo] = all.filter {
        ["gemma-4-e2b-q4km", "gemma-4-e4b-q4km", "llama-3.2-3b-q4km"].contains($0.id)
    }

    public static func models(for family: ModelFamily) -> [ModelInfo] {
        all.filter { $0.family == family }
    }

    public static func model(id: String) -> ModelInfo? {
        all.first { $0.id == id }
    }
}
