import Foundation

public struct ToolCall: Sendable, Equatable {
    public let name: String
    public let arguments: String

    public init(name: String, arguments: String) {
        self.name = name
        self.arguments = arguments
    }

    public func decodedArguments<T: Decodable>(_ type: T.Type) throws -> T {
        guard let data = arguments.data(using: .utf8) else {
            throw LlamaError.tokenizationFailed
        }
        return try JSONDecoder().decode(type, from: data)
    }
}
