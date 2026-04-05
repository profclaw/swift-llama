import Foundation

public struct ToolCallParser: Sendable {
    private enum State: Sendable {
        case normal
        case collectingCodeBlock(buffer: String)
        case collectingXMLTag(buffer: String)
    }

    private var state: State = .normal
    private var pendingText: String = ""

    public init() {}

    public mutating func process(_ text: String) -> [StreamChunk] {
        var chunks: [StreamChunk] = []
        pendingText += text

        while !pendingText.isEmpty {
            switch state {
            case .normal:
                if let codeBlockRange = pendingText.range(of: "```json\n") {
                    let before = String(pendingText[pendingText.startIndex..<codeBlockRange.lowerBound])
                    if !before.isEmpty {
                        chunks.append(.text(before))
                    }
                    pendingText = String(pendingText[codeBlockRange.upperBound...])
                    state = .collectingCodeBlock(buffer: "")
                } else if let xmlRange = pendingText.range(of: "<tool_call>") {
                    let before = String(pendingText[pendingText.startIndex..<xmlRange.lowerBound])
                    if !before.isEmpty {
                        chunks.append(.text(before))
                    }
                    pendingText = String(pendingText[xmlRange.upperBound...])
                    state = .collectingXMLTag(buffer: "")
                } else if couldBePartialMarker(pendingText) {
                    return chunks
                } else {
                    chunks.append(.text(pendingText))
                    pendingText = ""
                }

            case .collectingCodeBlock(var buffer):
                if let endRange = pendingText.range(of: "\n```") {
                    buffer += String(pendingText[pendingText.startIndex..<endRange.lowerBound])
                    pendingText = String(pendingText[endRange.upperBound...])
                    state = .normal

                    if let toolCall = parseToolCallJSON(buffer.trimmingCharacters(in: .whitespacesAndNewlines)) {
                        chunks.append(.toolCall(toolCall))
                    } else {
                        chunks.append(.text("```json\n\(buffer)\n```"))
                    }
                } else {
                    state = .collectingCodeBlock(buffer: buffer + pendingText)
                    pendingText = ""
                    return chunks
                }

            case .collectingXMLTag(var buffer):
                if let endRange = pendingText.range(of: "</tool_call>") {
                    buffer += String(pendingText[pendingText.startIndex..<endRange.lowerBound])
                    pendingText = String(pendingText[endRange.upperBound...])
                    state = .normal

                    if let toolCall = parseToolCallJSON(buffer.trimmingCharacters(in: .whitespacesAndNewlines)) {
                        chunks.append(.toolCall(toolCall))
                    } else {
                        chunks.append(.text("<tool_call>\(buffer)</tool_call>"))
                    }
                } else {
                    state = .collectingXMLTag(buffer: buffer + pendingText)
                    pendingText = ""
                    return chunks
                }
            }
        }

        return chunks
    }

    public mutating func flush() -> [StreamChunk] {
        var chunks: [StreamChunk] = []

        switch state {
        case .normal:
            if !pendingText.isEmpty {
                chunks.append(.text(pendingText))
                pendingText = ""
            }
        case .collectingCodeBlock(let buffer):
            chunks.append(.text("```json\n\(buffer)\(pendingText)"))
            pendingText = ""
            state = .normal
        case .collectingXMLTag(let buffer):
            chunks.append(.text("<tool_call>\(buffer)\(pendingText)"))
            pendingText = ""
            state = .normal
        }

        return chunks
    }

    private func couldBePartialMarker(_ text: String) -> Bool {
        let markers = ["```json\n", "<tool_call>"]
        for marker in markers {
            for i in 1..<marker.count {
                let suffix = String(marker.prefix(i))
                if text.hasSuffix(suffix) {
                    return true
                }
            }
        }
        return false
    }

    private func parseToolCallJSON(_ json: String) -> ToolCall? {
        guard let data = json.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let name = obj["name"] as? String else {
            return nil
        }

        let arguments: String
        if let args = obj["arguments"] {
            if let argsData = try? JSONSerialization.data(withJSONObject: args) {
                arguments = String(data: argsData, encoding: .utf8) ?? "{}"
            } else {
                arguments = "{}"
            }
        } else {
            arguments = "{}"
        }

        return ToolCall(name: name, arguments: arguments)
    }
}
