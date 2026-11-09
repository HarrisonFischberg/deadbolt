import SwiftUI

struct RootView: View {
    @Environment(ProgressStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var choosingLevel = false   // true while the level picker is open over Home
    @State private var showingSettings = false
    @AppStorage(ThemeChoice.storageKey) private var theme: ThemeChoice = .default
    @AppStorage(Appearance.storageKey) private var appearance: Appearance = .default
    var body: some View {
        Group {
            if !store.onboarded { WelcomeView() }
            else if store.level == nil {
                LevelPickerView(initial: .secure).transition(.move(edge: .leading))
            }
            else { HomeView(onBack: { choosingLevel = true }, onSettings: { showingSettings = true }).transition(.move(edge: .trailing)) }
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.35, bounce: 0.15), value: store.level == nil)
        .id(theme)   // theme colours are read when views are built, so rebuild everything below when the theme changes
        .tint(DB.accentText)   // dynamic: indigo in light mode, light indigo in dark so toolbar and list text stays readable
        .sheet(isPresented: $showingSettings) { SettingsView() }   // outside .id so changing the theme keeps Settings open
        // Changing level opens the picker as a full-screen cover over Home. Sliding Home (a NavigationStack with a
        // large title and a glass toolbar) sideways left its bar and title drawn over the picker mid-animation.
        .fullScreenCover(isPresented: $choosingLevel) {
            LevelPickerView(initial: store.level ?? .secure, isChanging: true) { choosingLevel = false }
                .tint(DB.accentText)   // presentations don't inherit the root tint, so Close fell back to system blue
        }
        .onChange(of: appearance, initial: true) { _, new in new.apply() }
        .overlay(alignment: .bottom) {
            if store.deletedSnapshot != nil {
                HStack { Text("All data deleted"); Spacer(); Button("Undo") { store.undoReset() }.fontWeight(.semibold) }
                    .padding(DB.Space.l).background(.regularMaterial, in: RoundedRectangle(cornerRadius: DB.Radius.chip))
                    .padding(DB.Space.xl).transition(.move(edge: .bottom).combined(with: .opacity))
                    .task {
                        AccessibilityNotification.Announcement("All data deleted. Undo is available.").post()
                        try? await Task.sleep(for: .seconds(UIAccessibility.isVoiceOverRunning ? 10 : 2)); withAnimation { store.clearUndo() }  // longer for VoiceOver users
                    }
            }
        }
        .animation(.default, value: store.deletedSnapshot != nil)
    }
}

struct WelcomeView: View {
    @Environment(ProgressStore.self) private var store
    var body: some View {
        ZStack { DB.paper.ignoresSafeArea()
            VStack(alignment: .leading, spacing: DB.Space.xl) {
                Spacer()
                Image(systemName: "lock.shield.fill").font(.system(size: 64)).foregroundStyle(DB.accent).accessibilityHidden(true)
                Text("DeadBolt").font(.dbDisplay()).tracking(-1.5).accessibilityAddTraits(.isHeader)
                Text("A guided walkthrough to tighten your iPhone's settings, one at a time.").font(.title3)
                Text("iOS doesn't let apps see or change your settings, so DeadBolt can't check your work. It shows you where to go and why, and you tick each step off yourself. Nothing leaves your phone.")
                    .foregroundStyle(DB.textSecondary)
                Spacer()
                Button("Continue") { store.finishOnboarding() }.buttonStyle(DBButtonStyle())
            }.padding(DB.Space.xl)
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
        VStack(alignment: .leading, spacing: DB.Space.m) {
            if isChanging {
                Button { onDone?() } label: { Label("Close", systemImage: "xmark").font(.headline) }
                    .frame(minHeight: DB.minTarget, alignment: .leading)
            }
            Text("STEP 01 / PICK A LEVEL").font(.dbLabel).tracking(1).foregroundStyle(DB.accentText)
            Text("Select your security level").font(.dbDisplay(.title)).tracking(-1).accessibilityAddTraits(.isHeader)
            Text("Each level includes the one before it.").font(.subheadline).foregroundStyle(DB.textSecondary)
            if isChanging {
                Label(doneSoFar > 0
                      ? "Steps you've marked done (\(doneSoFar)) are kept as a guide. DeadBolt can't confirm them, so they aren't guaranteed."
                      : "Anything you mark done is kept as a guide if you change level. DeadBolt can't confirm it, so it isn't guaranteed.",
                      systemImage: "info.circle")
                    .font(.footnote).foregroundStyle(DB.textSecondary)
            }
            VStack(spacing: DB.Space.m) {
                ForEach(Level.allCases) { l in LevelCard(level: l, isSelected: selected == l) { selected = l } }
            }.padding(.top, DB.Space.xs)
        }
        .padding(.horizontal, DB.Space.xl).padding(.vertical, DB.Space.l)
    }

    var body: some View {
        ZStack { DB.paper.ignoresSafeArea()
            ViewThatFits(in: .vertical) {
                content.frame(maxHeight: .infinity, alignment: .top)
                ScrollView { content }
            }
            .safeAreaInset(edge: .bottom) {
                Button(isChanging ? "Switch to \(selected.name)" : "Start \(selected.name)") { choose() }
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
