import SwiftUI

struct RootView: View {
    @Environment(ProgressStore.self) private var store
    var body: some View {
        Group {
            if !store.onboarded { WelcomeView() }
            else if store.level == nil { LevelPickerView() }
            else { HomeView() }
        }
        .tint(DB.accentFill)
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
    var body: some View {
        ZStack { DB.paper.ignoresSafeArea()
            ScrollView { VStack(alignment: .leading, spacing: DB.Space.xl) {
                Image(systemName: "lock.shield.fill").font(.system(size: 56)).foregroundStyle(DB.accent).accessibilityHidden(true)
                Text("STEP 01 / PICK A LEVEL").font(.dbLabel).tracking(1).foregroundStyle(DB.accentText)
                Text("Select your security level").font(.dbDisplay()).tracking(-1.5).accessibilityAddTraits(.isHeader)
                Text("Each level includes the one before it. You can change this later and your progress is kept.")
                    .font(.subheadline).foregroundStyle(DB.textSecondary)
                VStack(spacing: DB.Space.m) {
                    ForEach(Level.allCases) { l in LevelCard(level: l, isSelected: selected == l) { selected = l } }
                }.dbSpring(value: selected)
            }.padding(DB.Space.xl) }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: DB.Space.s) {
                    Button(isChanging ? "Switch to \(selected.name)" : "Start \(selected.name)") { store.setLevel(selected); onDone?() }
                        .buttonStyle(DBButtonStyle())
                    if isChanging { Button("Cancel") { onDone?() }.buttonStyle(DBButtonStyle(kind: .secondary)) }
                }.padding(DB.Space.xl).background(DB.paper)
            }
        }
    }
}
