import SwiftUI

struct RootView: View {
    @Environment(ProgressStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var path = NavigationPath()   // level picker is the root; Home is pushed on top once a level is chosen
    @State private var showingSettings = false
    @State private var celebrating: Chapter?
    @AppStorage(Appearance.storageKey) private var appearance: Appearance = .default
    var body: some View {
        Group {
            if !store.onboarded { WelcomeView() }
            else {
                NavigationStack(path: $path) {
                    LevelPickerView(initial: store.level ?? .secure, isChanging: store.level != nil) { showHome(animated: !reduceMotion) }
                        .dbHeaderBar()
                        .navigationDestination(for: HomeRoute.self) { _ in
                            HomeView(path: $path, onSettings: { showingSettings = true })
                        }
                }
                // Launch with a saved level (or Undo after Delete) lands on Home; deleting everything goes back to the root.
                .onChange(of: store.level == nil, initial: true) { _, noLevel in
                    if noLevel { path = NavigationPath() } else if path.isEmpty { showHome(animated: false) }
                }
            }
        }
        .tint(DB.accentText)   // dynamic: indigo in light mode, light indigo in dark so toolbar and list text stays readable
        .sheet(isPresented: $showingSettings) { SettingsView() }
        .onChange(of: appearance, initial: true) { _, new in new.apply() }
        .overlay(alignment: .bottom) {
            if store.deletedSnapshot != nil {
                HStack { Text("All data deleted"); Spacer(); Button("Undo") { store.undoReset() }.fontWeight(.semibold).frame(minWidth: DB.minTarget, minHeight: DB.minTarget) }
                    .padding(.horizontal, DB.Space.l).padding(.vertical, DB.Space.xs).background(.regularMaterial, in: RoundedRectangle(cornerRadius: DB.Radius.chip))
                    .padding(DB.Space.xl).transition(reduceMotion ? .opacity : .move(edge: .bottom).combined(with: .opacity))
                    .task {
                        AccessibilityNotification.Announcement("All data deleted. Undo is available.").post()
                        try? await Task.sleep(for: .seconds(UIAccessibility.isVoiceOverRunning ? 10 : 6)); withAnimation { store.clearUndo() }  // longer for VoiceOver users
                    }
            }
        }
        .animation(.default, value: store.deletedSnapshot != nil)
        .sensoryFeedback(trigger: store.deletedSnapshot != nil) { _, deleted in deleted ? DB.Haptic.deleted : nil }
        // Finishing a chapter. Watched here, not in Home: Home is covered by the step screen when it happens,
        // and a covered screen's onChange doesn't run (seen on iOS 27), which left the step screen stuck.
        .onChange(of: store.state.entries) { old, new in
            guard store.level != nil, !store.lastMarkQuiet, new.count == old.count + 1 else { return }   // one step marked, not an Undo of Delete
            if let ch = Completion.newlyCompleted(chapters: ContentStore.shared.chapters, steps: levelSteps, old: old, new: new) {
                var t = Transaction(); t.disablesAnimations = true   // straight to the main list, no pop animation showing the prior page
                withTransaction(t) { path = NavigationPath([HomeRoute()]) }
                celebrating = ch
            }
        }
        .overlay {
            ZStack {   // holds the fade, so it never animates the navigation underneath
                if let ch = celebrating {
                    CelebrationView(chapter: ch, finishedEverything: levelSteps.allSatisfy { store.entry($0.id) != nil },
                                    handled: store.doneCount(in: levelSteps), total: levelSteps.count) { celebrating = nil }
                        .transition(.opacity)
                }
            }
            .dbAnimation(DB.Motion.select, value: celebrating != nil)
        }
        #if DEBUG
        // Store screenshots (store/screenshots.sh): `-shot step:<id>`, `-shot guide:<id>`, `-shot chapter:<id>` or `-shot sheet:settings` opens that screen over Home.
        .task {
            guard let shot = UserDefaults.standard.string(forKey: "shot")?.split(separator: ":").map(String.init), shot.count == 2 else { return }
            let content = ContentStore.shared
            try? await Task.sleep(for: .seconds(1))   // Home has to be on screen before its destinations exist
            if shot[0] == "guide", let g = content.guides.first(where: { $0.id == shot[1] }) { path.append(g) }
            if shot[0] == "chapter", let c = content.chapters.first(where: { $0.id == shot[1] }) { path.append(c) }
            if shot[0] == "sheet", shot[1] == "settings" { showingSettings = true }
            if shot[0] == "step", let s = content.step(id: shot[1]) {
                path.append(StepRoute(steps: content.steps(level: store.level ?? .everyday, ios: Device.ios).filter { $0.chapter == s.chapter }, start: s))
            }
        }
        #endif
    }
}

/// Marker for Home in the shared NavigationStack.
struct HomeRoute: Hashable {}

extension RootView {
    private var levelSteps: [Step] { ContentStore.shared.steps(level: store.level ?? .everyday, ios: Device.ios) }

    private func showHome(animated: Bool) {
        var t = Transaction(); t.disablesAnimations = !animated
        withTransaction(t) { path = NavigationPath([HomeRoute()]) }
    }
}

struct WelcomeView: View {
    @Environment(ProgressStore.self) private var store
    var body: some View {
        NavigationStack {   // only for the indigo bar, which also turns the status bar light
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    VStack(alignment: .leading, spacing: DB.Space.l) {
                        ShieldMark(width: 72, onHeader: true)
                        Text("DeadBolt").font(.dbDisplay()).tracking(-1.5).foregroundStyle(DB.onHeader).accessibilityAddTraits(.isHeader)
                    }
                    .dbHeader()
                    VStack(alignment: .leading, spacing: DB.Space.l) {
                        Text("A guided walkthrough to tighten your iPhone's settings, one at a time.").font(.title3.weight(.semibold))
                        Text("iOS doesn't let apps see or change your settings, so DeadBolt can't check your work. It shows you where to go and why, and you tick each step off yourself. Nothing leaves your phone.")
                            .foregroundStyle(DB.textSecondary)
                    }
                    .dbSheet()
                }
            }
            .background(DB.paper)
            .safeAreaInset(edge: .bottom) {
                Button("Continue") { store.finishOnboarding() }.buttonStyle(DBButtonStyle()).padding(DB.Space.xl).background(DB.paper)
            }
            .dbHeaderBar()
        }
    }
}

struct LevelPickerView: View {
    @Environment(ProgressStore.self) private var store
    @State private var selected: Level
    var isChanging = false
    var onDone: (() -> Void)?
    init(initial: Level = .secure, isChanging: Bool = false, onDone: (() -> Void)? = nil) {
        _selected = State(initialValue: initial); self.isChanging = isChanging; self.onDone = onDone
    }

    private var doneSoFar: Int { store.state.entries.values.filter { $0.status == .done }.count }

    /// Everything on the screen. Shown on one page when it fits; scrolls only on small phones or very large text.
    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: DB.Space.s) {
                Text("STEP 01 / PICK A LEVEL").font(.dbLabel).tracking(1).foregroundStyle(DB.onHeaderMuted)
                Text("Select your security level").font(.dbDisplay(.title)).tracking(-1).foregroundStyle(DB.onHeader).accessibilityAddTraits(.isHeader)
                Text("Each level includes the one before it.").font(.subheadline).foregroundStyle(DB.onHeader)
            }
            .dbHeader(bottom: DB.Space.l + DB.Radius.sheet)
            VStack(alignment: .leading, spacing: DB.Space.m) {
            if isChanging {
                Label(doneSoFar > 0
                      ? "Steps you've marked done (\(doneSoFar)) are kept as a guide. DeadBolt can't confirm them, so they aren't guaranteed."
                      : "Anything you mark done is kept as a guide if you change level. DeadBolt can't confirm it, so it isn't guaranteed.",
                      systemImage: "info.circle")
                    .font(.footnote).foregroundStyle(DB.textSecondary)
            }
            VStack(spacing: DB.Space.m) {
                ForEach(Level.allCases) { l in LevelCard(level: l, isSelected: selected == l) { selected = l } }
            }
            }
            .dbSheet()
        }
    }

    var body: some View {
        ZStack { DB.paper.ignoresSafeArea()
            ViewThatFits(in: .vertical) {
                content.frame(maxHeight: .infinity, alignment: .top)
                ScrollView { content }
            }
            .sensoryFeedback(DB.Haptic.pick, trigger: selected)
            .safeAreaInset(edge: .bottom) {
                Button(!isChanging ? "Start \(selected.name)" : selected == store.level ? "Keep \(selected.name)" : "Switch to \(selected.name)") { choose() }
                    .buttonStyle(DBButtonStyle()).padding(DB.Space.xl).background(DB.paper)
            }
        }
    }

    private func choose() {
        let changed = store.level != nil && store.level != selected
        store.setLevel(selected)
        if changed {
            let carried = ContentStore.shared.steps(level: selected, ios: Device.ios).filter { store.entry($0.id)?.status == .done }.count
            store.carriedOverNote = carried > 0 ? carried : nil
        }
        onDone?()
    }
}

// Home hides the system back button (it has its own house button), which also switches off the edge-swipe back
// gesture. Turn it back on whenever there is a screen to go back to.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() { super.viewDidLoad(); interactivePopGestureRecognizer?.delegate = self }
    public func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool { viewControllers.count > 1 && transitionCoordinator == nil }   // not mid-push: a swipe then freezes the stack
}
