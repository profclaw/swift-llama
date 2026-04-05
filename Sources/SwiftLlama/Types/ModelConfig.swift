import Foundation

public struct ModelConfig: Sendable {
    public var contextSize: UInt32
    public var batchSize: Int32
    public var gpuLayers: GPULayers
    public var threads: Int
    public var seed: UInt32

    public init(
        contextSize: UInt32 = 4096,
        batchSize: Int32 = 512,
        gpuLayers: GPULayers = .all,
        threads: Int = 0,
        seed: UInt32 = 0xFFFFFFFF
    ) {
        self.contextSize = contextSize
        self.batchSize = batchSize
        self.gpuLayers = gpuLayers
        self.threads = threads
        self.seed = seed
    }

    public var effectiveThreads: Int {
        let maxThreads = ProcessInfo.processInfo.processorCount
        if threads <= 0 {
            return min(max(maxThreads - 2, 1), 8)
        }
        return min(threads, maxThreads)
    }
}

public enum GPULayers: Sendable, Equatable {
    case all
    case none
    case count(Int32)

    public var rawValue: Int32 {
        switch self {
        case .all: 999
        case .none: 0
        case .count(let n): n
        }
    }
}
