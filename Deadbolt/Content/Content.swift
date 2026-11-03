import Foundation

struct Chapter: Codable, Identifiable, Equatable {
    let id: String
    let title: String
    let summary: String
    let order: Int
}

struct Step: Codable, Identifiable, Equatable {
    enum Kind: String, Codable { case setting, education, offDevice }
    enum Verify: String, Codable { case manual, passcode, biometrics, iosUpToDate }

    let id: String                      // permanent: saved progress is keyed on it
    let chapter: String
    let kind: Kind
    let title: String
    let why: String
    let path: [String]
    let pathByMajor: [String: [String]]?  // override path on a given iOS major, e.g. "17"
    let instructions: [String]
    let tradeoff: String?
    let level: Int
    let situations: [String]
    let minIOS: String
    let verify: Verify
    let offDevice: Bool
    let recheckAfterUpdate: Bool

    var stepLevel: Level { Level(rawValue: level) ?? .lockdown }

    /// The Settings path for this iOS major version, falling back to the default.
    func path(forMajor major: Int) -> [String] { pathByMajor?[String(major)] ?? path }
}

struct Catalog: Codable {
    let contentVersion: Int
    let verifiedOn: String?             // nil until paths are checked on a device
    let latestKnownIOS: String?         // newest iOS this app version knows about; no network lookup
    let chapters: [Chapter]
    let steps: [Step]
}

struct IOSVersion: Comparable, Equatable {
    let parts: [Int]
    init?(_ string: String) {
        let p = string.split(separator: ".").compactMap { Int($0) }
        guard !p.isEmpty, p.count == string.split(separator: ".").count else { return nil }
        parts = p
    }
    var major: Int { parts[0] }
    static func < (a: IOSVersion, b: IOSVersion) -> Bool {
        let n = max(a.parts.count, b.parts.count)
        for i in 0..<n {
            let x = i < a.parts.count ? a.parts[i] : 0, y = i < b.parts.count ? b.parts[i] : 0
            if x != y { return x < y }
        }
        return false
    }
}

struct ContentStore {
    let catalog: Catalog

    static let shared: ContentStore = {
        guard let url = Bundle.main.url(forResource: "steps", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let catalog = try? JSONDecoder().decode(Catalog.self, from: data) else {
            fatalError("steps.json missing or invalid")  // bundled content; a failure is a build bug
        }
        return ContentStore(catalog: catalog)
    }()

    var chapters: [Chapter] { catalog.chapters.sorted { $0.order < $1.order } }

    /// Steps for a level on a given iOS version, in chapter order.
    func steps(level: Level, ios: IOSVersion) -> [Step] {
        let order = Dictionary(uniqueKeysWithValues: chapters.map { ($0.id, $0.order) })
        return catalog.steps.enumerated()
            .filter { $0.element.level <= level.rawValue && (IOSVersion($0.element.minIOS).map { $0 <= ios } ?? false) }
            .sorted { (order[$0.element.chapter] ?? 0, $0.offset) < (order[$1.element.chapter] ?? 0, $1.offset) }
            .map(\.element)
    }

    func step(id: String) -> Step? { catalog.steps.first { $0.id == id } }
}

extension Step: Hashable { func hash(into h: inout Hasher) { h.combine(id) } }

/// A step screen to push: the steps in its list and the one to open first.
struct StepRoute: Hashable { let steps: [Step]; let start: Step }
