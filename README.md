# swift-llama

**Run LLMs natively in Swift. Actor-safe. Streaming. Tool-calling. Metal-accelerated.**

![Swift 6](https://img.shields.io/badge/Swift-6.0-orange) ![Platforms](https://img.shields.io/badge/Platforms-macOS%2014%20%7C%20iOS%2017%20%7C%20visionOS-blue) ![License](https://img.shields.io/badge/License-MIT-green)

A production-grade Swift package for running LLMs locally via [llama.cpp](https://github.com/ggml-org/llama.cpp). Built for Swift 6 strict concurrency with actors, `async/await`, and `AsyncThrowingStream`.

## Features

- **Actor-isolated inference** — thread-safe by design, Swift 6 strict concurrency
- **Streaming tokens** — `AsyncThrowingStream` for real-time token generation
- **Chat templates** — Gemma, Llama 3, Mistral, ChatML built-in, or bring your own
- **Tool call parsing** — streaming state machine detects tool calls as they generate
- **Model downloader** — download GGUF models from HuggingFace with progress + SHA256 verification
- **Metal GPU acceleration** — configurable GPU layer offloading
- **Model catalog** — pre-defined popular models with recommended configs
- **Zero external dependencies** — just llama.cpp (pre-built xcframework)

## Quick Start

```swift
import SwiftLlama

// Load a model
let model = try LlamaModel(path: "path/to/model.gguf", config: .init(gpuLayers: .all))
let llama = try LlamaActor(model: model)

// Stream a response
for try await chunk in llama.chat(messages: [.user("Hello!")], template: .gemma) {
    switch chunk {
    case .text(let token): print(token, terminator: "")
    case .toolCall(let call): print("Tool: \(call.name)(\(call.arguments))")
    }
}
```

## Installation

Add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/profclaw/swift-llama", from: "0.1.0"),
]
```

Then add `"SwiftLlama"` to your target dependencies.

## Usage

### Model Loading

```swift
let model = try LlamaModel(
    path: "/path/to/model.gguf",
    config: ModelConfig(
        contextSize: 8192,
        gpuLayers: .all,    // .all, .none, .count(20)
        threads: 8
    )
)
```

### Streaming Chat

```swift
let llama = try LlamaActor(model: model, params: .balanced)

let stream = llama.chat(
    messages: [
        .system("You are a helpful assistant."),
        .user("What is Swift concurrency?")
    ],
    template: .gemma
)

for try await chunk in stream {
    switch chunk {
    case .text(let token): print(token, terminator: "")
    case .toolCall(let call): await handleTool(call)
    }
}
```

### Chat Templates

```swift
// Built-in templates
llama.chat(messages: messages, template: .gemma)
llama.chat(messages: messages, template: .llama3)
llama.chat(messages: messages, template: .mistral)
llama.chat(messages: messages, template: .chatML)

// Custom template
struct MyTemplate: ChatTemplateProtocol {
    let stopTokens = ["<|end|>"]
    func format(_ messages: [ChatMessage]) -> String { /* ... */ }
}
llama.chat(messages: messages, template: .custom(MyTemplate()))
```

### Sampling Parameters

```swift
// Presets
let llama = try LlamaActor(model: model, params: .greedy)
let llama = try LlamaActor(model: model, params: .creative)
let llama = try LlamaActor(model: model, params: .balanced)

// Custom
let params = SamplingParams(temperature: 0.8, topP: 0.95, topK: 50, maxTokens: 4096)
```

### Downloading Models

```swift
let downloader = ModelDownloader()

// From catalog
for await event in downloader.download(model: ModelCatalog.recommended[0], to: modelsDir) {
    switch event {
    case .progress(let percent, _, _): print("\(Int(percent))%")
    case .verifying: print("Verifying...")
    case .completed(let url): print("Done: \(url.path)")
    case .failed(let error): print("Error: \(error)")
    }
}

// Browse available models
let gemmaModels = ModelCatalog.models(for: .gemma)
```

## Supported Models

| Model | Family | Size | Template |
|-------|--------|------|----------|
| Gemma 4 E2B | Gemma | 2.9 GB | `.gemma` |
| Gemma 4 E4B | Gemma | 5.4 GB | `.gemma` |
| Llama 3.2 3B | Llama | 2.0 GB | `.llama3` |
| Mistral 7B v0.3 | Mistral | 4.4 GB | `.mistral` |
| Phi-3.5 Mini | Phi | 2.4 GB | `.chatML` |
| Qwen 2.5 3B | Qwen | 2.1 GB | `.chatML` |

Any GGUF model works — the catalog is just a convenience.

## Requirements

- macOS 14+ / iOS 17+ / visionOS 1+
- Swift 6.0+
- Apple Silicon recommended (Intel supported, slower)

## License

MIT — see [LICENSE](LICENSE).

## Built by

[ProfClaw](https://github.com/profclaw) — makers of [ProfClaw Studio](https://profclaw.ai), the native macOS AI assistant.
