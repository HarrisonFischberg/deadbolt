import XCTest
@testable import Deadbolt

final class ContentValidationTests: XCTestCase {
    let store = ContentStore.shared

    func testIDsAreUnique() {
        let ids = store.catalog.steps.map(\.id)
        XCTAssertEqual(ids.count, Set(ids).count)
    }

    func testEveryStepHasKnownChapterAndLevel() {
        let chapters = Set(store.catalog.chapters.map(\.id))
        for s in store.catalog.steps {
            XCTAssertTrue(chapters.contains(s.chapter), s.id)
            XCTAssertTrue((1...3).contains(s.level), s.id)
        }
    }

    func testStepsHaveCopy() {
        for s in store.catalog.steps {
            XCTAssertFalse(s.title.isEmpty, s.id)
            XCTAssertFalse(s.why.isEmpty, s.id)
            XCTAssertFalse(s.instructions.isEmpty, s.id)
            if s.kind == .setting { XCTAssertFalse(s.path.isEmpty, s.id) }
            XCTAssertNotNil(IOSVersion(s.minIOS), s.id)
        }
    }

    func testNoPrivateSettingsURLs() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "steps", withExtension: "json"))
        let text = try String(contentsOf: url)
        XCTAssertFalse(text.lowercased().contains("prefs:"))
    }

    func testPerVersionPathsDiffer() {
        let mail = store.step(id: "mail-privacy")!
        XCTAssertEqual(mail.path(forMajor: 18), ["Settings", "Apps", "Mail", "Privacy Protection"])
        XCTAssertEqual(mail.path(forMajor: 17), ["Settings", "Mail", "Privacy Protection"])
        let keys = store.step(id: "security-keys")!   // path verified on iOS 27.2
        XCTAssertEqual(keys.path(forMajor: 27).last, "Add Security Key")
        XCTAssertEqual(keys.path(forMajor: 18).last, "Security Keys")
    }

    /// A step whose path changes with the iOS version must not spell one version's path out in its instructions.
    func testVersionedStepsDontHardCodeAPath() {
        for s in store.catalog.steps where s.pathByMajor != nil {
            XCTAssertFalse(s.instructions.contains { $0.contains("›") }, s.id)
        }
    }

    func testOnlySettingsPathsSayOpenSettings() {
        for s in store.catalog.steps where s.path.first != "Settings" {
            XCTAssertFalse(s.instructions.contains("Open the Settings app."), s.id)
        }
    }

    func testFilteringByLevelAndVersion() throws {
        let v17 = try XCTUnwrap(IOSVersion("17.0")), v173 = try XCTUnwrap(IOSVersion("17.3"))
        let everyday17 = store.steps(level: .everyday, ios: v17)
        XCTAssertFalse(everyday17.contains { $0.id == "stolen-device-protection" })
        XCTAssertTrue(store.steps(level: .everyday, ios: v173).contains { $0.id == "stolen-device-protection" })
        XCTAssertTrue(store.steps(level: .everyday, ios: v173).allSatisfy { $0.level == 1 })
        XCTAssertGreaterThan(store.steps(level: .lockdown, ios: v173).count, store.steps(level: .secure, ios: v173).count)
    }

    func testVersionOrdering() throws {
        XCTAssertLessThan(try XCTUnwrap(IOSVersion("17.3")), try XCTUnwrap(IOSVersion("17.10")))
        XCTAssertNil(IOSVersion("abc"))
    }
}

final class ContentCopyTests: XCTestCase {
    func testTitlesHaveNoEmoji() {
        let c = ContentStore.shared.catalog
        for t in c.chapters.map(\.title) + c.steps.map(\.title) {
            XCTAssertFalse(t.unicodeScalars.contains { $0.properties.isEmojiPresentation }, t)
        }
    }
}
