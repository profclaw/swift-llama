public enum StreamChunk: Sendable {
    case text(String)
    case toolCall(ToolCall)
}
