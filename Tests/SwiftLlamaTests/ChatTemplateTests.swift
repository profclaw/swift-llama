import Testing
@testable import SwiftLlama

@Suite("ChatTemplate")
struct ChatTemplateTests {
    @Test("Gemma format — user only")
    func gemmaUserOnly() {
        let messages: [ChatMessage] = [.user("Hello")]
        let result = ChatTemplate.gemma.format(messages)
        #expect(result == "<start_of_turn>user\nHello<end_of_turn>\n<start_of_turn>model\n")
    }

    @Test("Gemma format — system + user")
    func gemmaSystemUser() {
        let messages: [ChatMessage] = [
            .system("Be helpful."),
            .user("Hello")
        ]
        let result = ChatTemplate.gemma.format(messages)
        #expect(result.contains("<start_of_turn>user\nBe helpful.\n\nHello<end_of_turn>"))
    }

    @Test("Gemma format — multi-turn")
    func gemmaMultiTurn() {
        let messages: [ChatMessage] = [
            .user("Hi"),
            .assistant("Hello!"),
            .user("How are you?")
        ]
        let result = ChatTemplate.gemma.format(messages)
        #expect(result.contains("<start_of_turn>user\nHi<end_of_turn>"))
        #expect(result.contains("<start_of_turn>model\nHello!<end_of_turn>"))
        #expect(result.contains("<start_of_turn>user\nHow are you?<end_of_turn>"))
        #expect(result.hasSuffix("<start_of_turn>model\n"))
    }

    @Test("Llama3 format")
    func llama3() {
        let messages: [ChatMessage] = [
            .system("Be helpful."),
            .user("Hello")
        ]
        let result = ChatTemplate.llama3.format(messages)
        #expect(result.contains("<|start_header_id|>system<|end_header_id|>"))
        #expect(result.contains("Be helpful."))
        #expect(result.contains("<|start_header_id|>user<|end_header_id|>"))
        #expect(result.contains("Hello"))
        #expect(result.hasSuffix("<|start_header_id|>assistant<|end_header_id|>\n\n"))
    }

    @Test("ChatML format")
    func chatML() {
        let messages: [ChatMessage] = [.user("Hello")]
        let result = ChatTemplate.chatML.format(messages)
        #expect(result.contains("<|im_start|>user\nHello<|im_end|>"))
        #expect(result.hasSuffix("<|im_start|>assistant\n"))
    }

    @Test("Mistral format")
    func mistral() {
        let messages: [ChatMessage] = [.user("Hello")]
        let result = ChatTemplate.mistral.format(messages)
        #expect(result.contains("[INST] Hello [/INST]"))
    }

    @Test("Stop tokens")
    func stopTokens() {
        #expect(ChatTemplate.gemma.stopTokens.contains("<end_of_turn>"))
        #expect(ChatTemplate.llama3.stopTokens.contains("<|eot_id|>"))
        #expect(ChatTemplate.chatML.stopTokens.contains("<|im_end|>"))
    }
}
