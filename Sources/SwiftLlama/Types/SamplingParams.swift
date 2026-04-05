public struct SamplingParams: Sendable {
    public var temperature: Float
    public var topP: Float
    public var topK: Int32
    public var repeatPenalty: Float
    public var maxTokens: Int32

    public init(
        temperature: Float = 0.7,
        topP: Float = 0.9,
        topK: Int32 = 40,
        repeatPenalty: Float = 1.1,
        maxTokens: Int32 = 2048
    ) {
        self.temperature = temperature
        self.topP = topP
        self.topK = topK
        self.repeatPenalty = repeatPenalty
        self.maxTokens = maxTokens
    }

    public static let greedy = SamplingParams(temperature: 0.0, topP: 1.0, topK: 1)
    public static let creative = SamplingParams(temperature: 1.0, topP: 0.95, topK: 50)
    public static let balanced = SamplingParams(temperature: 0.7, topP: 0.9, topK: 40)
}
