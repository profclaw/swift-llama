import Foundation

public enum DownloadEvent: Sendable {
    case progress(percent: Double, bytesDownloaded: Int64, totalBytes: Int64)
    case verifying
    case completed(URL)
    case failed(LlamaError)
}
