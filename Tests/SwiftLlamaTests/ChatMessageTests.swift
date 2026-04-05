import Testing
@testable import SwiftLlama

@Suite("ChatMessage")
struct ChatMessageTests {
    @Test("System message factory")
    func system() {
        let msg = ChatMessage.system("You are helpful.")
        #expect(msg.role == .system)
        #expect(msg.content == "You are helpful.")
    }

    @Test("User message factory")
    func user() {
        let msg = ChatMessage.user("Hello")
        #expect(msg.role == .user)
        #expect(msg.content == "Hello")
    }

    @Test("Assistant message factory")
    func assistant() {
        let msg = ChatMessage.assistant("Hi there")
        #expect(msg.role == .assistant)
        #expect(msg.content == "Hi there")
    }

    @Test("Tool result message factory")
    func toolResult() {
        let msg = ChatMessage.toolResult(name: "weather", content: "{\"temp\":72}")
        #expect(msg.role == .tool)
        #expect(msg.content == "{\"temp\":72}")
        #expect(msg.toolName == "weather")
    }
}
