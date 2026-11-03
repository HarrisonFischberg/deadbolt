import Foundation
import Observation

/// Saved progress. Lives only on this device, keyed by permanent step id.
@Observable
final class ProgressStore {
    enum Status: String, Codable { case done, skipped, notApplicable }
    struct Entry: Codable, Equatable { var status: Status; var date: Date; var ios: String }
    struct State: Codable, Equatable {
        var onboarded = false
        var level: Level?
        var entries: [String: Entry] = [:]
        var lastSeenIOS: String?
    }

    private(set) var state: State
    private let url: URL

    init(url: URL = ProgressStore.defaultURL) {
        self.url = url
        if let data = try? Data(contentsOf: url), let s = try? JSONDecoder().decode(State.self, from: data) {
            state = s
        } else {
            state = State()  // missing or unreadable file: start fresh rather than crash
        }
    }

    static var defaultURL: URL {
        let dir = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)) ?? FileManager.default.temporaryDirectory
        return dir.appendingPathComponent("progress.json")
    }

    var level: Level? { state.level }
    var onboarded: Bool { state.onboarded }
    func entry(_ id: String) -> Entry? { state.entries[id] }

    func finishOnboarding() { state.onboarded = true; save() }
    func setLevel(_ l: Level) { state.level = l; save() }

    func mark(_ id: String, _ status: Status, ios: String) {
        state.entries[id] = Entry(status: status, date: Date(), ios: ios); save()
    }
    /// Restores the previous entry (nil removes it). Used by Undo.
    func restore(_ id: String, to entry: Entry?) { state.entries[id] = entry; save() }

    func doneCount(in steps: [Step]) -> Int { steps.filter { state.entries[$0.id] != nil }.count }

    /// The iOS version we last saw, if it differs from `current`. nil on first launch or when unchanged.
    func iosChange(current: String) -> String? {
        guard let last = state.lastSeenIOS, last != current else { return nil }
        return last
    }
    func acknowledgeIOS(_ current: String) { state.lastSeenIOS = current; save() }

    /// Clears entries so those steps show as not done again.
    func recheck(_ ids: [String]) { for id in ids { state.entries[id] = nil }; save() }

    func reset() { state = State(); save() }

    private func save() {
        guard let data = try? JSONEncoder().encode(state) else { return }
        try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        var u = url; var v = URLResourceValues(); v.isExcludedFromBackup = true; try? u.setResourceValues(v)
    }
}
