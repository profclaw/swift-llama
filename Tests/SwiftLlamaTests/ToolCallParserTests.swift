import Testing
@testable import SwiftLlama

@Suite("ToolCallParser")
struct ToolCallParserTests {
    @Test("Plain text passes through")
    func plainText() {
        var parser = ToolCallParser()
        let chunks = parser.process("Hello world")
        #expect(chunks.count == 1)
        if case .text(let t) = chunks[0] {
            #expect(t == "Hello world")
        } else {
            Issue.record("Expected text chunk")
        }
    }

    @Test("Detects tool call with code block JSON")
    func codeBlockToolCall() {
        var parser = ToolCallParser()

        let input = "I'll help you with that.\n```json\n{\"name\": \"open_app\", \"arguments\": {\"app_name\": \"Safari\"}}\n```\n"

        let chunks = parser.process(input)
        let toolCalls = chunks.compactMap { chunk -> ToolCall? in
            if case .toolCall(let tc) = chunk { return tc }
            return nil
        }

        #expect(toolCalls.count == 1)
        #expect(toolCalls[0].name == "open_app")
        #expect(toolCalls[0].arguments.contains("Safari"))
    }

    @Test("Detects tool call with XML tags")
    func xmlTagToolCall() {
        var parser = ToolCallParser()

        let input = "<tool_call>\n{\"name\": \"search_web\", \"arguments\": {\"query\": \"weather today\"}}\n</tool_call>"

        let chunks = parser.process(input)
        let toolCalls = chunks.compactMap { chunk -> ToolCall? in
            if case .toolCall(let tc) = chunk { return tc }
            return nil
        }

        #expect(toolCalls.count == 1)
        #expect(toolCalls[0].name == "search_web")
    }

    @Test("No false positive on refusal text")
    func noFalsePositive() {
        var parser = ToolCallParser()
        let chunks = parser.process("I'm sorry, I can't do that. The JSON format would be like {\"name\": \"x\"} but I won't execute it.")
        let toolCalls = chunks.compactMap { chunk -> ToolCall? in
            if case .toolCall(let tc) = chunk { return tc }
            return nil
        }
        #expect(toolCalls.isEmpty)
    }

    @Test("Multiple tool calls in one response")
    func multipleToolCalls() {
        var parser = ToolCallParser()

        let input = "Let me do two things.\n```json\n{\"name\": \"open_app\", \"arguments\": {\"app_name\": \"Safari\"}}\n```\nAnd then:\n```json\n{\"name\": \"open_url\", \"arguments\": {\"url\": \"https://github.com\"}}\n```\n"

        let chunks = parser.process(input)
        let toolCalls = chunks.compactMap { chunk -> ToolCall? in
            if case .toolCall(let tc) = chunk { return tc }
            return nil
        }

        #expect(toolCalls.count == 2)
        #expect(toolCalls[0].name == "open_app")
        #expect(toolCalls[1].name == "open_url")
    }

    @Test("Streaming token-by-token detection")
    func streamingDetection() {
        var parser = ToolCallParser()
        var allChunks: [StreamChunk] = []

        let tokens = ["```", "json\n", "{\"name\":", " \"test\"", ", \"arguments\":", " {}}", "\n```"]

        for token in tokens {
            allChunks.append(contentsOf: parser.process(token))
        }
        allChunks.append(contentsOf: parser.flush())

        let toolCalls = allChunks.compactMap { chunk -> ToolCall? in
            if case .toolCall(let tc) = chunk { return tc }
            return nil
        }

        #expect(toolCalls.count == 1)
        #expect(toolCalls[0].name == "test")
    }

    @Test("Plain JSON without markers is not detected")
    func plainJsonIgnored() {
        var parser = ToolCallParser()
        let chunks = parser.process("{\"key\": \"value\"}")
        let toolCalls = chunks.compactMap { chunk -> ToolCall? in
            if case .toolCall(let tc) = chunk { return tc }
            return nil
        }
        #expect(toolCalls.isEmpty)
    }
}
