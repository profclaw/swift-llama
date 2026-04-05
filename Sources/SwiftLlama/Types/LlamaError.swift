import Foundation

public enum LlamaError: Error, Sendable {
    case failedToLoadModel(path: String)
    case failedToCreateContext
    case tokenizationFailed
    case decodingFailed(status: Int32)
    case kvCacheFull
    case cancelled
    case downloadFailed(underlying: String)
    case checksumMismatch(expected: String, actual: String)
    case invalidModelPath(String)
}

extension LlamaError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .failedToLoadModel(let path):
            "Failed to load model from: \(path)"
        case .failedToCreateContext:
            "Failed to create inference context"
        case .tokenizationFailed:
            "Failed to tokenize input"
        case .decodingFailed(let status):
            "Decoding failed with status: \(status)"
        case .kvCacheFull:
            "KV cache is full — context window exceeded"
        case .cancelled:
            "Inference was cancelled"
        case .downloadFailed(let underlying):
            "Download failed: \(underlying)"
        case .checksumMismatch(let expected, let actual):
            "Checksum mismatch — expected: \(expected), got: \(actual)"
        case .invalidModelPath(let path):
            "Invalid model path: \(path)"
        }
    }
}
