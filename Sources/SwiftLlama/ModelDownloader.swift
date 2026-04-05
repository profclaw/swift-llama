import Foundation
import CryptoKit
import os.log

public actor ModelDownloader {
    private static let logger = Logger(
        subsystem: "com.profclaw.swift-llama",
        category: "ModelDownloader"
    )

    public init() {}

    public func download(
        from source: ModelSource,
        to destination: URL,
        expectedSHA256: String? = nil
    ) -> AsyncStream<DownloadEvent> {
        AsyncStream { continuation in
            Task {
                await self.performDownload(
                    url: source.downloadURL,
                    destination: destination,
                    expectedSHA256: expectedSHA256,
                    continuation: continuation
                )
            }
        }
    }

    public func download(
        model: ModelInfo,
        to directory: URL
    ) -> AsyncStream<DownloadEvent> {
        let fileName: String
        switch model.source {
        case .huggingFace(_, let file): fileName = file
        case .url(let url): fileName = url.lastPathComponent
        }

        let destination = directory.appendingPathComponent(fileName)
        return download(
            from: model.source,
            to: destination,
            expectedSHA256: model.sha256
        )
    }

    private func performDownload(
        url: URL,
        destination: URL,
        expectedSHA256: String?,
        continuation: AsyncStream<DownloadEvent>.Continuation
    ) async {
        do {
            let dir = destination.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

            var request = URLRequest(url: url)
            var existingBytes: Int64 = 0
            if FileManager.default.fileExists(atPath: destination.path) {
                let attrs = try FileManager.default.attributesOfItem(atPath: destination.path)
                existingBytes = attrs[.size] as? Int64 ?? 0
                request.setValue("bytes=\(existingBytes)-", forHTTPHeaderField: "Range")
            }

            let (asyncBytes, response) = try await URLSession.shared.bytes(for: request)

            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) || httpResponse.statusCode == 206 else {
                continuation.yield(.failed(.downloadFailed(underlying: "HTTP \((response as? HTTPURLResponse)?.statusCode ?? 0)")))
                continuation.finish()
                return
            }

            let totalBytes = (httpResponse.expectedContentLength > 0)
                ? httpResponse.expectedContentLength + existingBytes
                : -1

            let handle: FileHandle
            if httpResponse.statusCode == 206 {
                handle = try FileHandle(forWritingTo: destination)
                handle.seekToEndOfFile()
            } else {
                FileManager.default.createFile(atPath: destination.path, contents: nil)
                handle = try FileHandle(forWritingTo: destination)
                existingBytes = 0
            }

            var bytesDownloaded = existingBytes
            var lastReportedPercent = -1.0
            var buffer = Data()
            let bufferSize = 1024 * 1024

            for try await byte in asyncBytes {
                buffer.append(byte)

                if buffer.count >= bufferSize {
                    handle.write(buffer)
                    bytesDownloaded += Int64(buffer.count)
                    buffer.removeAll(keepingCapacity: true)

                    if totalBytes > 0 {
                        let percent = Double(bytesDownloaded) / Double(totalBytes) * 100
                        if percent - lastReportedPercent >= 0.5 {
                            continuation.yield(.progress(
                                percent: percent,
                                bytesDownloaded: bytesDownloaded,
                                totalBytes: totalBytes
                            ))
                            lastReportedPercent = percent
                        }
                    }
                }
            }

            if !buffer.isEmpty {
                handle.write(buffer)
                bytesDownloaded += Int64(buffer.count)
            }
            handle.closeFile()

            Self.logger.info("Download complete: \(bytesDownloaded) bytes")

            if let expected = expectedSHA256, !expected.isEmpty {
                continuation.yield(.verifying)
                let actual = try sha256(of: destination)
                if actual.lowercased() != expected.lowercased() {
                    try? FileManager.default.removeItem(at: destination)
                    continuation.yield(.failed(.checksumMismatch(expected: expected, actual: actual)))
                    continuation.finish()
                    return
                }
                Self.logger.info("SHA256 verified")
            }

            continuation.yield(.completed(destination))
            continuation.finish()

        } catch {
            Self.logger.error("Download failed: \(error)")
            continuation.yield(.failed(.downloadFailed(underlying: error.localizedDescription)))
            continuation.finish()
        }
    }

    private func sha256(of fileURL: URL) throws -> String {
        let handle = try FileHandle(forReadingFrom: fileURL)
        var hasher = SHA256()
        let chunkSize = 1024 * 1024 * 10

        while autoreleasepool(invoking: {
            let data = handle.readData(ofLength: chunkSize)
            guard !data.isEmpty else { return false }
            hasher.update(data: data)
            return true
        }) {}

        handle.closeFile()
        let digest = hasher.finalize()
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
