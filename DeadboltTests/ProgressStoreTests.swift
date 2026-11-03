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

final class UpdateAndVerificationTests: XCTestCase {
    private func tmp() -> URL { FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json") }
    struct Fake: DeviceChecking { var hasPasscode: Bool; var iosVersion: IOSVersion }

    func testIOSChangeDetected() {
        let s = ProgressStore(url: tmp())
        XCTAssertNil(s.iosChange(current: "18.4"))          // first launch: nothing to compare
        s.acknowledgeIOS("18.4")
        XCTAssertNil(s.iosChange(current: "18.4"))
        XCTAssertEqual(s.iosChange(current: "18.5"), "18.4")
        s.acknowledgeIOS("18.5")
        XCTAssertNil(s.iosChange(current: "18.5"))
    }

    func testRecheckClearsEntries() {
        let s = ProgressStore(url: tmp())
        s.mark("a", .done, ios: "18.0"); s.mark("b", .done, ios: "18.0")
        s.recheck(["a"])
        XCTAssertNil(s.entry("a")); XCTAssertNotNil(s.entry("b"))
    }

    func testVerification() throws {
        let store = ContentStore.shared
        let pass = try XCTUnwrap(store.step(id: "passcode-set")), up = try XCTUnwrap(store.step(id: "ios-up-to-date")), other = try XCTUnwrap(store.step(id: "auto-lock"))
        let v = try XCTUnwrap(IOSVersion("18.0"))
        XCTAssertEqual(Verification.result(for: pass, checks: Fake(hasPasscode: true, iosVersion: v), latestKnownIOS: v), true)
        XCTAssertEqual(Verification.result(for: pass, checks: Fake(hasPasscode: false, iosVersion: v), latestKnownIOS: v), false)
        XCTAssertEqual(Verification.result(for: up, checks: Fake(hasPasscode: true, iosVersion: v), latestKnownIOS: try XCTUnwrap(IOSVersion("18.1"))), false)
        XCTAssertNil(Verification.result(for: other, checks: Fake(hasPasscode: true, iosVersion: v), latestKnownIOS: v))
    }
}
