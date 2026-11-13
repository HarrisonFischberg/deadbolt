import SwiftUI

struct StepView: View {
    @Environment(ProgressStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let steps: [Step]
    var showsProgress = true   // false: no chapter pop-up, no done haptic
    @State var index: Int
    @State private var undo: (id: String, previous: ProgressStore.Entry?, index: Int)?
    private let checks: DeviceChecking = LiveDeviceChecks()
    @ScaledMetric(relativeTo: .footnote) private var badge: CGFloat = 24
    @State private var undoTask: Task<Void, Never>?
    @State private var doneTaps = 0   // haptic trigger: the step's own status can't be one, because Done also moves to the next step
    @State private var lastRecord = Date.distantPast
    @AccessibilityFocusState private var titleFocused: Bool

    init(steps: [Step], start: Step, showsProgress: Bool = true) { self.steps = steps; self.showsProgress = showsProgress; _index = State(initialValue: steps.firstIndex(of: start) ?? 0) }

    private var s: Step { steps[index] }
    private var chapterTitle: String { ContentStore.shared.chapters.first { $0.id == s.chapter }?.title ?? "Step" }

    var body: some View {
        ZStack { DB.paper.ignoresSafeArea()
            // The buttons sit at the end of the page: at the bottom of the screen when the step is short, after the copy when it is long, so they never cover it.
            GeometryReader { geo in ScrollViewReader { proxy in ScrollView { VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: DB.Space.m) {
                    Text("\(chapterTitle.uppercased()) · \(String(format: "%02d", index + 1)) / \(String(format: "%02d", steps.count))").font(.dbLabel).foregroundStyle(DB.onHeaderMuted)
                        .accessibilityLabel("\(chapterTitle), step \(index + 1) of \(steps.count)")
                    Text(s.title).font(.dbDisplay(.title)).tracking(-1).foregroundStyle(DB.onHeader)
                        .accessibilityAddTraits(.isHeader).accessibilityFocused($titleFocused)
                    Pips(handled: steps.map { store.entry($0.id) != nil }, current: index, onHeader: true).padding(.top, DB.Space.xs)
                }
                .dbHeader(bottom: DB.Space.l + DB.Radius.sheet).id("top")
                VStack(alignment: .leading, spacing: DB.Space.l) {
                Text(s.why)
                verifiedBadge
                if s.kind == .setting { Breadcrumb(path: s.path(forMajor: Device.ios.major)) }
                else { Label(s.kind == .offDevice ? "Done outside Settings" : "Good to know", systemImage: "info.circle").font(.footnote.weight(.semibold)).foregroundStyle(DB.accentText) }
                VStack(alignment: .leading, spacing: DB.Space.s) {
                    ForEach(Array(s.instructions.enumerated()), id: \.offset) { i, t in
                        HStack(alignment: .top, spacing: DB.Space.s) {
                            Text("\(i + 1)").font(.footnote.monospaced().bold()).frame(width: badge, height: badge)
                                .background(DB.accentFill, in: Circle()).foregroundStyle(.white).accessibilityHidden(true)
                            Text(t)
                        }
                    }
                }
                if let t = s.tradeoff { TradeoffNote(text: t) }
                if let e = store.entry(s.id) { Text("Marked \(label(e.status)) on iOS \(e.ios). This is your own note; DeadBolt can't confirm it.").font(.footnote).foregroundStyle(DB.textSecondary) }
                Spacer(minLength: 0)
                actions
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .id(index).transition(.opacity).dbAnimation(DB.Motion.select, value: index)   // the next step fades in over the last
                .dbSheet()
            }.frame(minHeight: geo.size.height) }
            .onChange(of: index) { _, _ in proxy.scrollTo("top", anchor: .top) }  // a new step starts at its title
            } }
        }
        .sensoryFeedback(DB.Haptic.done, trigger: doneTaps)
        .onChange(of: index) { _, _ in titleFocused = true }  // keep VoiceOver on the new step
        .navigationBarTitleDisplayMode(.inline).dbHeaderBar()
        .toolbar { ToolbarItemGroup(placement: .topBarTrailing) {
            Button { goBack() } label: { Image(systemName: "chevron.up") }.disabled(index == 0).accessibilityLabel("Previous step")
            Button { index += 1 } label: { Image(systemName: "chevron.down") }.disabled(index == steps.count - 1).accessibilityLabel("Next step")
        } }
    }

    private var actions: some View {
        VStack(spacing: DB.Space.s) {
            Button("Done") { record(.done) }.buttonStyle(DBButtonStyle())
            ViewThatFits(in: .horizontal) {  // stack the buttons when large text won't fit side by side
                HStack(spacing: DB.Space.s) { skipButtons }
                VStack(spacing: DB.Space.s) { skipButtons }
            }
            if index > 0 || undo != nil {
                // One short row so "Saved / Undo" never adds height or covers the copy above.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: DB.Space.m) { previousButton; Spacer(minLength: 0); savedUndo }
                    VStack(spacing: DB.Space.xs) { previousButton; savedUndo }
                }
            }
        }
    }

    @ViewBuilder private var previousButton: some View {
        if index > 0 {   // step back to fix a mistake; the earlier answer stays until you change it
            Button { goBack() } label: { Label("Previous step", systemImage: "chevron.left").font(.subheadline.weight(.semibold)) }
                .frame(minHeight: DB.minTarget).foregroundStyle(DB.accentText)
        }
    }

    @ViewBuilder private var savedUndo: some View {
        if let u = undo {
            HStack(spacing: DB.Space.s) {
                Label("Saved", systemImage: "checkmark").font(.subheadline).foregroundStyle(DB.textSecondary)
                Button("Undo") { store.restore(u.id, to: u.previous); index = u.index; undo = nil }
                    .font(.subheadline.weight(.semibold)).frame(minWidth: DB.minTarget, minHeight: DB.minTarget).foregroundStyle(DB.accentText)
            }.transition(.opacity)
        }
    }

    /// Live result for the few things iOS lets us check; nil means self-reported.
    private var verified: Bool? { Verification.result(for: s, checks: checks, latestKnownIOS: ContentStore.shared.latestKnownIOS) }

    @ViewBuilder private var verifiedBadge: some View {
        switch verified {
        case true?: Label("Checked on this iPhone: this looks good.", systemImage: "checkmark.seal.fill").font(.footnote.weight(.semibold)).foregroundStyle(DB.accentText)
        case false?: Label(s.verify == .passcode ? "Checked on this iPhone: no passcode found." : "Checked on this iPhone: you may not be on the latest iOS this app knows about.", systemImage: "exclamationmark.triangle.fill").font(.footnote.weight(.semibold)).foregroundStyle(.orange)
        case nil: EmptyView()
        }
    }

    private func goBack() {
        guard index > 0 else { return }
        undo = nil; undoTask?.cancel()   // the Saved bar belongs to the step we're leaving
        index -= 1
    }

    @ViewBuilder private var skipButtons: some View {
        Button("Skip") { record(.skipped) }.buttonStyle(DBButtonStyle(kind: .secondary))
        Button("Doesn't apply") { record(.notApplicable) }.buttonStyle(DBButtonStyle(kind: .secondary))
    }

    private func record(_ status: ProgressStore.Status) {
        // The button stays under the finger when the next step arrives, so a double tap would answer that one unread.
        guard Date().timeIntervalSince(lastRecord) > 0.4 else { return }
        lastRecord = Date()
        let previous = store.entry(s.id)
        let before = store.state.entries
        store.mark(s.id, status, ios: UIDevice.current.systemVersion, quiet: !showsProgress)
        // Finishing a chapter: Home jumps straight to the main list and shows the pop-up (with its own haptic), so don't also advance or pop here.
        let levelSteps = ContentStore.shared.steps(level: store.level ?? .everyday, ios: Device.ios)
        if showsProgress, Completion.newlyCompleted(chapters: ContentStore.shared.chapters, steps: levelSteps, old: before, new: store.state.entries) != nil { return }
        if status == .done, showsProgress { doneTaps += 1 }
        dbAnimate { undo = (s.id, previous, index) }
        AccessibilityNotification.Announcement("Saved. Undo is available.").post()
        undoTask?.cancel()
        undoTask = Task { try? await Task.sleep(for: .seconds(8)); if !Task.isCancelled { dbAnimate { undo = nil } } }
        if index < steps.count - 1 { index += 1 } else { dismiss() }
    }

    private func label(_ s: ProgressStore.Status) -> String {
        switch s { case .done: "done"; case .skipped: "skipped"; case .notApplicable: "not applicable" }
    }
}
