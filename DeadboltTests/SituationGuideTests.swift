import XCTest
@testable import Deadbolt

final class SituationGuideTests: XCTestCase {
    let store = ContentStore.shared

    func testGuidesAreUniqueAndPointAtRealSteps() {
        let ids = store.catalog.situations.map(\.id)
        XCTAssertEqual(ids.count, Set(ids).count)
        for g in store.guides {
            XCTAssertFalse(g.steps.isEmpty, g.id)
            XCTAssertEqual(g.steps.count, Set(g.steps).count, "\(g.id) lists a step twice")
            for id in g.steps { XCTAssertNotNil(store.step(id: id), "\(g.id) points at missing step \(id)") }
            XCTAssertFalse(g.title.isEmpty || g.summary.isEmpty || g.intro.isEmpty, g.id)
        }
    }

    func testEveryTaggedStepIsInItsGuide() {
        let guides = Dictionary(uniqueKeysWithValues: store.guides.map { ($0.id, Set($0.steps)) })
        for s in store.catalog.steps {
            for tag in s.situations {
                XCTAssertTrue(guides[tag]?.contains(s.id) ?? false, "\(s.id) is tagged \(tag) but isn't in that guide")
            }
        }
    }

    func testBorderAndProtestSayNotLegalAdvice() {
        for id in ["border", "protest"] {
            XCTAssertEqual(store.guides.first { $0.id == id }?.notLegalAdvice, true, id)
        }
    }

    func testAccessGuideLeadsWithSafetyCheckAndIsNotGamified() throws {
        let g = try XCTUnwrap(store.guides.first { $0.id == "access" })
        XCTAssertEqual(g.steps.first, "safety-check")
        XCTAssertFalse(g.showsProgress)
        XCTAssertNotNil(g.caution)
    }

    func testGuideStepsIgnoreLevelButRespectIOSVersion() throws {
        let g = try XCTUnwrap(store.guides.first { $0.id == "border" })
        let steps = store.steps(for: g, ios: try XCTUnwrap(IOSVersion("27.0")))
        XCTAssertEqual(steps.first?.id, "border-prep")
        XCTAssertTrue(steps.contains { $0.level == 3 })
        XCTAssertTrue(store.steps(for: g, ios: try XCTUnwrap(IOSVersion("1.0"))).isEmpty)
    }
}

final class ThemeTests: XCTestCase {
    private func defaults() -> UserDefaults {
        let name = "ThemeTests-" + UUID().uuidString
        return UserDefaults(suiteName: name)!
    }

    func testStartsOnVaultIndigoAndMatchSystem() {
        let d = defaults()
        XCTAssertEqual(ThemeChoice.current(in: d), .vaultIndigo)
        XCTAssertEqual(Appearance.current(in: d), .system)
        XCTAssertEqual(Appearance.system.interfaceStyle, .unspecified)
    }

    func testRemembersChoices() {
        let d = defaults()
        d.set(ThemeChoice.classicBlue.rawValue, forKey: ThemeChoice.storageKey)
        d.set(Appearance.dark.rawValue, forKey: Appearance.storageKey)
        XCTAssertEqual(ThemeChoice.current(in: d), .classicBlue)
        XCTAssertEqual(Appearance.current(in: d), .dark)
    }

    func testUnknownSavedValueFallsBackToDefault() {
        let d = defaults()
        d.set("terracotta", forKey: ThemeChoice.storageKey)
        XCTAssertEqual(ThemeChoice.current(in: d), .vaultIndigo)
    }
}
