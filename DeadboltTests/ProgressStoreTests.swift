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
        XCTAssertNil(Verification.result(for: up, checks: Fake(hasPasscode: true, iosVersion: v), latestKnownIOS: v))   // never claims "up to date"
        XCTAssertNil(Verification.result(for: other, checks: Fake(hasPasscode: true, iosVersion: v), latestKnownIOS: v))
    }
}

final class PrivacyTests: XCTestCase {
    private func tmp() -> URL { FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json") }

    func testDeleteAndUndo() {
        let url = tmp(); defer { try? FileManager.default.removeItem(at: url) }
        let s = ProgressStore(url: url)
        s.finishOnboarding(); s.setLevel(.lockdown); s.mark("auto-lock", .done, ios: "18.0")
        s.reset()
        XCTAssertNil(s.level); XCTAssertNil(s.entry("auto-lock"))
        XCTAssertNil(ProgressStore(url: url).level)           // deletion reached disk
        s.undoReset()
        XCTAssertEqual(ProgressStore(url: url).level, .lockdown)
        XCTAssertEqual(s.entry("auto-lock")?.status, .done)
    }

    func testExportContainsOnlyProgress() throws {
        let s = ProgressStore(url: tmp())
        s.setLevel(.secure); s.mark("auto-lock", .done, ios: "18.0")
        let url = try XCTUnwrap(s.exportFile())
        let text = try String(contentsOf: url)
        XCTAssertTrue(text.contains("auto-lock")); XCTAssertTrue(text.contains("done"))
    }

    func testDeleteRemovesTheExportCopy() throws {
        let s = ProgressStore(url: tmp())
        s.mark("auto-lock", .done, ios: "18.0")
        let url = try XCTUnwrap(s.exportFile())
        s.reset()
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }

    func testPrivacyManifestDeclaresNoTrackingOrCollection() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        XCTAssertEqual(plist["NSPrivacyTracking"] as? Bool, false)
        XCTAssertEqual((plist["NSPrivacyCollectedDataTypes"] as? [Any])?.count, 0)
        XCTAssertEqual((plist["NSPrivacyTrackingDomains"] as? [Any])?.count, 0)
    }

    func testPolicyShipsInBundle() {
        XCTAssertNotNil(Bundle.main.url(forResource: "privacy-policy", withExtension: "md"))
    }
}

final class CompletionTests: XCTestCase {
    private func entry() -> ProgressStore.Entry { .init(status: .done, date: Date(), ios: "18.0") }
    private func step(_ id: String, _ ch: String) -> Step {
        let s = ContentStore.shared.catalog.steps[0]
        return Step(id: id, chapter: ch, kind: s.kind, title: id, why: "w", path: ["Settings"], pathByMajor: nil, instructions: ["i"],
                    tradeoff: nil, level: 1, situations: [], minIOS: "17.0", verify: .manual, recheckAfterUpdate: false)
    }
    private let chapters = [Chapter(id: "a", title: "A", summary: "", order: 1), Chapter(id: "b", title: "B", summary: "", order: 2), Chapter(id: "empty", title: "E", summary: "", order: 3)]

    func testFiresWhenLastStepIsHandled() {
        let steps = [step("a1", "a"), step("a2", "a"), step("b1", "b")]
        XCTAssertNil(Completion.newlyCompleted(chapters: chapters, steps: steps, old: [:], new: ["a1": entry()]))
        XCTAssertEqual(Completion.newlyCompleted(chapters: chapters, steps: steps, old: ["a1": entry()], new: ["a1": entry(), "a2": entry()])?.id, "a")
    }

    func testDoesNotRefireOrCountEmptyChapters() {
        let steps = [step("a1", "a")]
        let done = ["a1": entry()]
        XCTAssertNil(Completion.newlyCompleted(chapters: chapters, steps: steps, old: done, new: done))
        XCTAssertNil(Completion.newlyCompleted(chapters: chapters, steps: [], old: [:], new: [:]))
    }
}

final class LevelSwitchTests: XCTestCase {
    func testChangingLevelKeepsProgress() {
        let s = ProgressStore(url: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json"))
        s.setLevel(.everyday); s.mark("auto-lock", .done, ios: "18.0"); s.mark("airdrop", .skipped, ios: "18.0")
        s.setLevel(.lockdown)
        XCTAssertEqual(s.entry("auto-lock")?.status, .done)
        XCTAssertEqual(s.entry("airdrop")?.status, .skipped)
        XCTAssertEqual(s.level, .lockdown)
    }
}

final class AuditFixTests: XCTestCase {
    private func tmp() -> URL { FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json") }

    func testResetClearsSupportDraft() {
        let d = UserDefaults(suiteName: "AuditFixTests-" + UUID().uuidString)!
        d.set("my private note", forKey: SupportMail.draftKey); d.set("dark", forKey: Appearance.storageKey)
        ProgressStore(url: tmp(), defaults: d).reset()
        XCTAssertNil(d.string(forKey: SupportMail.draftKey))
        XCTAssertNil(d.string(forKey: Appearance.storageKey))
    }

    func testUnreadableFileIsNeverOverwrittenAndReloadRestoresIt() throws {
        let url = tmp(); defer { try? FileManager.default.removeItem(at: url); try? FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: url.path) }
        let a = ProgressStore(url: url); a.setLevel(.lockdown); a.mark("auto-lock", .done, ios: "18.0")
        try FileManager.default.setAttributes([.posixPermissions: 0o000], ofItemAtPath: url.path)   // stands in for "protected data unavailable"
        try XCTSkipIf(FileManager.default.isReadableFile(atPath: url.path), "running as a user that can read anything")
        let b = ProgressStore(url: url)
        XCTAssertFalse(b.loaded)
        b.setLevel(.everyday); b.finishOnboarding()   // refused: must not reach disk
        try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: url.path)
        XCTAssertEqual(ProgressStore(url: url).level, .lockdown)   // the real file is intact
        b.refresh()
        XCTAssertTrue(b.loaded)
        XCTAssertEqual(b.level, .lockdown)
        XCTAssertEqual(b.entry("auto-lock")?.status, .done)
    }

    func testMissingFileIsAFreshInstall() {
        let s = ProgressStore(url: tmp())
        XCTAssertTrue(s.loaded)
    }

    func testQuietMarkFlagFollowsLatestMark() {
        let s = ProgressStore(url: tmp())
        s.mark("a", .done, ios: "18.0", quiet: true)
        XCTAssertTrue(s.lastMarkQuiet)
        s.mark("b", .done, ios: "18.0")
        XCTAssertFalse(s.lastMarkQuiet)
    }

    func testPolicyIsFinished() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "privacy-policy", withExtension: "md"))
        let text = try String(contentsOf: url, encoding: .utf8)
        XCTAssertFalse(text.hasPrefix("#") || text.contains("Draft for legal") || text.contains("to be added"))
        XCTAssertTrue(text.contains("Rare Creatures LLC") && text.contains(SupportMail.address))
    }
}
