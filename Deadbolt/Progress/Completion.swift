import Foundation

enum Completion {
    /// The first chapter that became fully handled between `old` and `new`, if any. Empty chapters never count.
    static func newlyCompleted(chapters: [Chapter], steps: [Step],
                               old: [String: ProgressStore.Entry], new: [String: ProgressStore.Entry]) -> Chapter? {
        chapters.first { ch in
            let own = steps.filter { $0.chapter == ch.id }
            return !own.isEmpty && own.allSatisfy { new[$0.id] != nil } && !own.allSatisfy { old[$0.id] != nil }
        }
    }
}
