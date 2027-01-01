import Foundation

/// ~/Library/Logs/MacScreenAdditions.log. Pencere başlığı ve uygulama adı yazılmaz.
enum Log {
    private static let queue = DispatchQueue(label: "log")
    private static let url = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
        .appending(path: "Logs/MacScreenAdditions.log")

    private static let isTesting = NSClassFromString("XCTestCase") != nil

    static func write(_ text: String) {
        guard !isTesting else { return }
        let line = "\(Date().formatted(.iso8601)) \(text)\n"
        queue.async {
            if let file = try? FileHandle(forWritingTo: url) {
                defer { try? file.close() }
                _ = try? file.seekToEnd()
                try? file.write(contentsOf: Data(line.utf8))
            } else {
                try? line.write(to: url, atomically: true, encoding: .utf8)
            }
        }
    }
}
