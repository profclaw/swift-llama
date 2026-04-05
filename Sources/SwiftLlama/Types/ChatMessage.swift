public struct ChatMessage: Sendable {
    public let role: Role
    public let content: String
    public let toolName: String?

    public init(role: Role, content: String, toolName: String? = nil) {
        self.role = role
        self.content = content
        self.toolName = toolName
    }

    public static func system(_ content: String) -> ChatMessage {
        ChatMessage(role: .system, content: content)
    }

    public static func user(_ content: String) -> ChatMessage {
        ChatMessage(role: .user, content: content)
    }

    public static func assistant(_ content: String) -> ChatMessage {
        ChatMessage(role: .assistant, content: content)
    }

    public static func toolResult(name: String, content: String) -> ChatMessage {
        ChatMessage(role: .tool, content: content, toolName: name)
    }

    public enum Role: String, Sendable {
        case system
        case user
        case assistant
        case tool
    }
}
