public protocol ChatTemplateProtocol: Sendable {
    func format(_ messages: [ChatMessage]) -> String
    var stopTokens: [String] { get }
}

public enum ChatTemplate: Sendable {
    case gemma
    case llama3
    case mistral
    case chatML
    case custom(ChatTemplateProtocol)
}

extension ChatTemplate: ChatTemplateProtocol {
    public func format(_ messages: [ChatMessage]) -> String {
        switch self {
        case .gemma: GemmaTemplate().format(messages)
        case .llama3: Llama3Template().format(messages)
        case .mistral: MistralTemplate().format(messages)
        case .chatML: ChatMLTemplate().format(messages)
        case .custom(let template): template.format(messages)
        }
    }

    public var stopTokens: [String] {
        switch self {
        case .gemma: GemmaTemplate().stopTokens
        case .llama3: Llama3Template().stopTokens
        case .mistral: MistralTemplate().stopTokens
        case .chatML: ChatMLTemplate().stopTokens
        case .custom(let template): template.stopTokens
        }
    }
}

// MARK: - Gemma

struct GemmaTemplate: ChatTemplateProtocol {
    let stopTokens = ["<end_of_turn>"]

    func format(_ messages: [ChatMessage]) -> String {
        var result = ""
        var systemContent: String?

        for message in messages {
            switch message.role {
            case .system:
                systemContent = message.content
            case .user:
                result += "<start_of_turn>user\n"
                if let sys = systemContent {
                    result += "\(sys)\n\n"
                    systemContent = nil
                }
                result += "\(message.content)<end_of_turn>\n"
            case .assistant:
                result += "<start_of_turn>model\n\(message.content)<end_of_turn>\n"
            case .tool:
                result += "<start_of_turn>user\n[Tool Result: \(message.toolName ?? "unknown")]\n\(message.content)<end_of_turn>\n"
            }
        }

        result += "<start_of_turn>model\n"
        return result
    }
}

// MARK: - Llama 3

struct Llama3Template: ChatTemplateProtocol {
    let stopTokens = ["<|eot_id|>", "<|end_of_text|>"]

    func format(_ messages: [ChatMessage]) -> String {
        var result = "<|begin_of_text|>"

        for message in messages {
            let role: String
            switch message.role {
            case .system: role = "system"
            case .user: role = "user"
            case .assistant: role = "assistant"
            case .tool: role = "tool"
            }
            result += "<|start_header_id|>\(role)<|end_header_id|>\n\n\(message.content)<|eot_id|>"
        }

        result += "<|start_header_id|>assistant<|end_header_id|>\n\n"
        return result
    }
}

// MARK: - ChatML

struct ChatMLTemplate: ChatTemplateProtocol {
    let stopTokens = ["<|im_end|>"]

    func format(_ messages: [ChatMessage]) -> String {
        var result = ""

        for message in messages {
            let role: String
            switch message.role {
            case .system: role = "system"
            case .user: role = "user"
            case .assistant: role = "assistant"
            case .tool: role = "tool"
            }
            result += "<|im_start|>\(role)\n\(message.content)<|im_end|>\n"
        }

        result += "<|im_start|>assistant\n"
        return result
    }
}

// MARK: - Mistral

struct MistralTemplate: ChatTemplateProtocol {
    let stopTokens = ["</s>"]

    func format(_ messages: [ChatMessage]) -> String {
        var result = "<s>"
        var systemPrefix = ""

        for message in messages {
            switch message.role {
            case .system:
                systemPrefix = "\(message.content)\n\n"
            case .user:
                result += "[INST] \(systemPrefix)\(message.content) [/INST]"
                systemPrefix = ""
            case .assistant:
                result += "\(message.content)</s>"
            case .tool:
                result += "[INST] [Tool: \(message.toolName ?? "")]\n\(message.content) [/INST]"
            }
        }

        return result
    }
}
