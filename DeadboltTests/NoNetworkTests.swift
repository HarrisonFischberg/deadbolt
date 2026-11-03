import XCTest

/// The app must contain no networking code. Scans the app's Swift sources for banned symbols.
final class NoNetworkTests: XCTestCase {
    func testNoNetworkOrPrivateAPI() throws {
        let appDir = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Deadbolt")
        let banned = ["URL" + "Session", "URL" + "Request", "NW" + "Connection", "import " + "Network",
                      "WK" + "WebView", "SFSafari" + "ViewController", "http" + "://", "https" + "://", "pre" + "fs:"]
        let files = try XCTUnwrap(FileManager.default.enumerator(at: appDir, includingPropertiesForKeys: nil))
        var scanned = 0
        for case let url as URL in files where url.pathExtension == "swift" {
            let text = try String(contentsOf: url)
            for b in banned { XCTAssertFalse(text.contains(b), "\(url.lastPathComponent) contains \(b)") }
            scanned += 1
        }
        XCTAssertGreaterThan(scanned, 0)
    }
}
