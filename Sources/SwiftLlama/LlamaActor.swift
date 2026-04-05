import Foundation
import os.log

public actor LlamaActor {
    private let llamaContext: LlamaContext
    private var sampling: LlamaSampling
    private var isCancelled = false

    private static let logger = Logger(
        subsystem: "com.profclaw.swift-llama",
        category: "LlamaActor"
    )

    public init(model: LlamaModel, params: SamplingParams = .balanced) throws {
        self.llamaContext = try model.makeContext()
        self.sampling = LlamaSampling(params: params)
    }

    public func cancel() {
        isCancelled = true
    }

    public func generate(
        prompt: String,
        params: SamplingParams? = nil
    ) -> AsyncThrowingStream<String, Error> {
        if let params {
            self.sampling = LlamaSampling(params: params)
        }

        return AsyncThrowingStream { continuation in
            Task {
                do {
                    try await self.runInference(prompt: prompt, params: params, continuation: continuation)
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    private func runInference(
        prompt: String,
        params: SamplingParams?,
        continuation: AsyncThrowingStream<String, Error>.Continuation
    ) async throws {
        isCancelled = false
        let maxTokens = params?.maxTokens ?? 2048

        // Tokenize
        let tokens = try llamaContext.tokenize(prompt)
        Self.logger.debug("Tokenized: \(tokens.count) tokens")

        // Fill initial batch
        llamaContext.clearBatch()
        for (i, token) in tokens.enumerated() {
            llamaContext.addTokenToBatch(
                token,
                position: Int32(i),
                logits: i == tokens.count - 1
            )
        }

        // Initial decode (process prompt)
        _ = try llamaContext.decode()

        // Generation loop
        var currentPosition = Int32(tokens.count)
        var temporaryInvalidCChars: [CChar] = []

        for _ in 0..<maxTokens {
            if isCancelled {
                throw LlamaError.cancelled
            }

            // Sample next token
            let newToken = sampling.sample(
                context: llamaContext.context,
                batchIndex: Int32(0)
            )

            // Check end of generation
            if llamaContext.isEndOfGeneration(newToken) {
                // Flush any remaining buffered chars
                if !temporaryInvalidCChars.isEmpty {
                    temporaryInvalidCChars.append(0)
                    // String(validatingUTF8:) deprecated in macOS 15+; keep for macOS 14 compat
                    if let remaining = String(validatingUTF8: temporaryInvalidCChars) {
                        continuation.yield(remaining)
                    }
                    temporaryInvalidCChars.removeAll()
                }
                break
            }

            // Convert token to string with UTF-8 handling
            let piece = llamaContext.tokenToString(newToken)
            temporaryInvalidCChars.append(contentsOf: piece)

            // Try to form a valid UTF-8 string
            temporaryInvalidCChars.append(0)
            if let tokenString = String(validatingUTF8: temporaryInvalidCChars) {
                temporaryInvalidCChars.removeAll()
                if !tokenString.isEmpty {
                    continuation.yield(tokenString)
                }
            } else {
                temporaryInvalidCChars.removeLast()
            }

            // Prepare next batch
            llamaContext.clearBatch()
            llamaContext.addTokenToBatch(newToken, position: currentPosition, logits: true)
            _ = try llamaContext.decode()

            currentPosition += 1
        }

        continuation.finish()
    }

    public func chat(
        messages: [ChatMessage],
        params: SamplingParams = .balanced,
        template: ChatTemplate = .gemma
    ) -> AsyncThrowingStream<StreamChunk, Error> {
        let prompt = template.format(messages)

        return AsyncThrowingStream { continuation in
            Task {
                do {
                    var parser = ToolCallParser()

                    for try await token in self.generate(prompt: prompt, params: params) {
                        let chunks = parser.process(token)
                        for chunk in chunks {
                            continuation.yield(chunk)
                        }
                    }

                    let remaining = parser.flush()
                    for chunk in remaining {
                        continuation.yield(chunk)
                    }

                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }
}
