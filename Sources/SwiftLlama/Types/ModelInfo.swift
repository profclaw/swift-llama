import Foundation

public struct ModelInfo: Sendable, Identifiable {
    public let id: String
    public let name: String
    public let family: ModelFamily
    public let quantization: String
    public let sizeBytes: Int64
    public let sha256: String
    public let source: ModelSource
    public let chatTemplate: ChatTemplate
    public let recommendedConfig: ModelConfig

    public init(
        id: String,
        name: String,
        family: ModelFamily,
        quantization: String,
        sizeBytes: Int64,
        sha256: String,
        source: ModelSource,
        chatTemplate: ChatTemplate,
        recommendedConfig: ModelConfig = ModelConfig()
    ) {
        self.id = id
        self.name = name
        self.family = family
        self.quantization = quantization
        self.sizeBytes = sizeBytes
        self.sha256 = sha256
        self.source = source
        self.chatTemplate = chatTemplate
        self.recommendedConfig = recommendedConfig
    }

    public var sizeDescription: String {
        let gb = Double(sizeBytes) / 1_073_741_824
        return String(format: "%.1f GB", gb)
    }
}

public enum ModelFamily: String, Sendable {
    case gemma
    case llama
    case mistral
    case phi
    case qwen
}

public enum ModelSource: Sendable {
    case huggingFace(repo: String, file: String)
    case url(URL)

    public var downloadURL: URL {
        switch self {
        case .huggingFace(let repo, let file):
            URL(string: "https://huggingface.co/\(repo)/resolve/main/\(file)")!
        case .url(let url):
            url
        }
    }
}
