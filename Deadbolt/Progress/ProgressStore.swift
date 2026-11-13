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
    /// Held briefly after a delete so the user can undo it. Never saved to disk.
    private(set) var deletedSnapshot: State?
    /// After switching level: how many already-done steps carried over. Shown once on Home; never saved.
    var carriedOverNote: Int?
    /// True when the latest mark came from a guide that hides progress, so no chapter pop-up follows. Never saved.
    private(set) var lastMarkQuiet = false
    private let url: URL
    private let defaults: UserDefaults
    /// False when the saved file exists but could not be read (e.g. the phone is locked and the file is protected).
    /// Nothing is written until a real load succeeds, so the saved progress is never overwritten with an empty state.
    private(set) var loaded = false

    init(url: URL = ProgressStore.defaultURL, defaults: UserDefaults = .standard) {
        self.url = url
        self.defaults = defaults
        state = State()
        load()
    }

    /// Missing file (fresh install) or a damaged one: start fresh. Any other read failure: stay "not loaded".
    private func load() {
        do {
            state = try JSONDecoder().decode(State.self, from: Data(contentsOf: url))
            loaded = true
        } catch let e as NSError where e.domain == NSCocoaErrorDomain && [NSFileReadNoSuchFileError, NSFileNoSuchFileError].contains(e.code) {
            loaded = true
        } catch is DecodingError {
            loaded = true
        } catch {
            loaded = false
        }
    }

    /// Call at launch, when the app becomes active and when protected data becomes available: retries a failed load,
    /// and upgrades a file saved by an older version to full protection.
    func refresh() {
        if !loaded { load() }
        guard loaded else { return }
        try? FileManager.default.setAttributes([.protectionKey: FileProtectionType.complete], ofItemAtPath: url.path)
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

    func mark(_ id: String, _ status: Status, ios: String, quiet: Bool = false) {
        lastMarkQuiet = quiet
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

    /// Deletes everything saved. The previous state is kept in memory for Undo until `clearUndo()`.
    func reset() {
        deletedSnapshot = state; state = State(); save(); try? FileManager.default.removeItem(at: Self.exportURL)
        defaults.removeObject(forKey: SupportMail.draftKey)   // the unsent support note
        defaults.removeObject(forKey: Appearance.storageKey)   // the appearance choice
    }
    func undoReset() { if let s = deletedSnapshot { state = s; deletedSnapshot = nil; save() } }
    func clearUndo() { deletedSnapshot = nil }

    /// The export copy made for the share sheet. `reset()` removes it, so deleting leaves no copy behind.
    static var exportURL: URL { FileManager.default.temporaryDirectory.appendingPathComponent("DeadBolt-progress.json") }

    /// Writes the saved progress to a temporary JSON file for the share sheet. Returns nil if it can't be written.
    func exportFile() -> URL? {
        let enc = JSONEncoder(); enc.outputFormatting = [.prettyPrinted, .sortedKeys]; enc.dateEncodingStrategy = .iso8601
        guard let data = try? enc.encode(state) else { return nil }
        let url = Self.exportURL
        do { try data.write(to: url, options: [.atomic, .completeFileProtection]); return url } catch { return nil }
    }

    private func save() {
        guard loaded, let data = try? JSONEncoder().encode(state) else { return }
        try? data.write(to: url, options: [.atomic, .completeFileProtection])
        var u = url; var v = URLResourceValues(); v.isExcludedFromBackup = true; try? u.setResourceValues(v)
    }
}
