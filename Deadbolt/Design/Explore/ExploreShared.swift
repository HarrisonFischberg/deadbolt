#if DEBUG
import SwiftUI

// Design exploration (branch design/explore, DEBUG only). Launch with `-design A`, `-design B` or `-design C`
// to see Home and Step restyled; without the argument the app is unchanged. See store/design-shots.sh.
// shortcut: the explore screens leave out the update banner, carry-over note, Saved/Undo row and chapter
// celebration (and search in A); a chosen direction gets applied to the real HomeView/StepView instead.
enum DesignDirection: String {
    case a = "A", b = "B", c = "C"
    static var current: DesignDirection? {
        UserDefaults.standard.string(forKey: "design").flatMap { DesignDirection(rawValue: $0.uppercased()) }
    }
}

/// What both Home variants read: the level's steps grouped by chapter, and the first step not handled yet.
struct ExploreModel {
    struct ChapterProgress: Identifiable {
        let chapter: Chapter, steps: [Step], handled: [Bool]
        var id: String { chapter.id }
        var count: Int { handled.filter { $0 }.count }
        var complete: Bool { count == steps.count }
    }
    let level: Level
    let steps: [Step]
    let chapters: [ChapterProgress]
    let handled: Int
    let next: Step?

    init(store: ProgressStore) {
        let content = ContentStore.shared
        level = store.level ?? .everyday
        let all = content.steps(level: level, ios: Device.ios)
        steps = all
        chapters = content.chapters.compactMap { ch in
            let s = all.filter { $0.chapter == ch.id }
            return s.isEmpty ? nil : ChapterProgress(chapter: ch, steps: s, handled: s.map { store.entry($0.id) != nil })
        }
        handled = store.doneCount(in: all)
        next = all.first { store.entry($0.id) == nil }
    }

    var nextChapter: ChapterProgress? { next.flatMap { n in chapters.first { $0.chapter.id == n.chapter } } }
    var nextRoute: StepRoute? { next.flatMap { n in nextChapter.map { StepRoute(steps: $0.steps, start: n) } } }
    var nextPosition: String {
        guard let n = next, let ch = nextChapter, let i = ch.steps.firstIndex(of: n) else { return "" }
        return "\(i + 1) of \(ch.steps.count)"
    }
    var levelLine: String { "\(level.name.uppercased()) · iOS \(UIDevice.current.systemVersion)" }
}

struct ExploreHome: View {
    @Environment(ProgressStore.self) private var store
    let direction: DesignDirection
    @Binding var path: NavigationPath
    let onSettings: () -> Void

    var body: some View {
        let model = ExploreModel(store: store)
        Group {
            switch direction {
            case .a: HomeA(model: model, path: $path)
            case .b: HomeB(model: model, path: $path)
            case .c: HomeC(model: model, path: $path)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { path.removeLast(path.count) } label: { Label("Home", systemImage: "house") }
            }
            ToolbarItemGroup(placement: .topBarTrailing) {
                if direction == .a { Button {} label: { Label("Search steps", systemImage: "magnifyingglass") } }
                Button(action: onSettings) { Label("Settings", systemImage: "gearshape") }
            }
        }
        .navigationBarBackButtonHidden()
        .navigationDestination(for: Chapter.self) { ch in ChapterView(chapter: ch, steps: model.steps.filter { $0.chapter == ch.id }) }
        .navigationDestination(for: SituationGuide.self) { SituationGuideView(guide: $0) }
        .navigationDestination(for: StepRoute.self) { ExploreStep(direction: direction, steps: $0.steps, start: $0.start) }
    }
}

/// Everything a Step variant shows and can do.
struct StepContext {
    let step: Step, index: Int, steps: [Step]
    let handled: [Bool]
    let chapterTitle: String
    let path: [String]
    let note: String?
    let record: (ProgressStore.Status) -> Void
    let previous: (() -> Void)?
    var counter: String { "\(String(format: "%02d", index + 1)) / \(String(format: "%02d", steps.count))" }
}

struct ExploreStep: View {
    @Environment(ProgressStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let direction: DesignDirection
    let steps: [Step]
    @State private var index: Int
    @State private var doneTaps = 0

    init(direction: DesignDirection, steps: [Step], start: Step) {
        self.direction = direction; self.steps = steps; _index = State(initialValue: steps.firstIndex(of: start) ?? 0)
    }

    var body: some View {
        let s = steps[index]
        let ctx = StepContext(
            step: s, index: index, steps: steps, handled: steps.map { store.entry($0.id) != nil },
            chapterTitle: ContentStore.shared.chapters.first { $0.id == s.chapter }?.title ?? "",
            path: s.path(forMajor: Device.ios.major),
            note: store.entry(s.id).map { "Marked \($0.status == .notApplicable ? "not applicable" : $0.status.rawValue) on iOS \($0.ios). This is your own note; DeadBolt can't confirm it." },
            record: { status in
                store.mark(s.id, status, ios: UIDevice.current.systemVersion)
                if status == .done { doneTaps += 1 }
                if index < steps.count - 1 { index += 1 } else { dismiss() }
            },
            previous: index > 0 ? { index -= 1 } : nil)
        Group {
            switch direction {
            case .a: StepA(ctx: ctx)
            case .b: StepB(ctx: ctx)
            case .c: StepC(ctx: ctx)
            }
        }
        .sensoryFeedback(.success, trigger: doneTaps)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItemGroup(placement: .topBarTrailing) {
            Button { index -= 1 } label: { Image(systemName: "chevron.up") }.disabled(index == 0).accessibilityLabel("Previous step")
            Button { index += 1 } label: { Image(systemName: "chevron.down") }.disabled(index == steps.count - 1).accessibilityLabel("Next step")
        } }
    }
}

/// Numbered instructions, shared shape; each direction passes its own badge look.
struct ExploreInstructions<Badge: View>: View {
    let items: [String]
    @ViewBuilder let badge: (Int) -> Badge
    var body: some View {
        VStack(alignment: .leading, spacing: DB.Space.m) {
            ForEach(Array(items.enumerated()), id: \.offset) { i, t in
                HStack(alignment: .firstTextBaseline, spacing: DB.Space.m) { badge(i + 1).accessibilityHidden(true); Text(t) }
            }
        }
    }
}
#endif
