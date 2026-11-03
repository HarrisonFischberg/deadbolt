import XCTest
@testable import Deadbolt

final class ProgressStoreTests: XCTestCase {
    private func tmp() -> URL { FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json") }

    func testPersistsAcrossRelaunch() {
        let url = tmp(); defer { try? FileManager.default.removeItem(at: url) }
        let a = ProgressStore(url: url)
        a.setLevel(.secure); a.mark("auto-lock", .done, ios: "18.4")
        let b = ProgressStore(url: url)
        XCTAssertEqual(b.level, .secure)
        XCTAssertEqual(b.entry("auto-lock")?.status, .done)
        XCTAssertEqual(b.entry("auto-lock")?.ios, "18.4")
    }

    func testUndoRestoresPreviousEntry() {
        let s = ProgressStore(url: tmp())
        s.mark("auto-lock", .skipped, ios: "18.0")
        let prev = s.entry("auto-lock")
        s.mark("auto-lock", .done, ios: "18.0")
        s.restore("auto-lock", to: prev)
        XCTAssertEqual(s.entry("auto-lock")?.status, .skipped)
        s.restore("auto-lock", to: nil)
        XCTAssertNil(s.entry("auto-lock"))
    }

    func testCorruptFileStartsFresh() throws {
        let url = tmp(); defer { try? FileManager.default.removeItem(at: url) }
        try Data("not json".utf8).write(to: url)
        XCTAssertNil(ProgressStore(url: url).level)
    }
}
