import SwiftUI

struct HomeView: View {
    @Environment(ProgressStore.self) private var store
    @Binding var path: NavigationPath   // the shared stack owned by RootView: [Home, ...]
    let onSettings: () -> Void
    @State private var query = ""
    @State private var celebrating: Chapter?
    private let content = ContentStore.shared

    private var level: Level { store.level ?? .everyday }
    private var steps: [Step] { content.steps(level: level, ios: Device.ios) }

    private var matches: [Step] {
        steps.filter { $0.title.localizedCaseInsensitiveContains(query) || $0.why.localizedCaseInsensitiveContains(query) || $0.path(forMajor: Device.ios.major).joined(separator: " ").localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        Group {
            ZStack { DB.paper.ignoresSafeArea()
                ScrollView { LazyVStack(alignment: .leading, spacing: DB.Space.l) {
                    Text("\(level.name.uppercased()) · iOS \(UIDevice.current.systemVersion)").font(.dbLabel).foregroundStyle(DB.accentText)
                    BoltProgress(done: store.doneCount(in: steps), total: steps.count)
                    Text("\(store.doneCount(in: steps)) of \(steps.count) steps handled").font(.subheadline).foregroundStyle(DB.textSecondary)
                    if let n = store.carriedOverNote {
                        CarryOverNote(count: n) { store.carriedOverNote = nil }
                    }
                    if let from = store.iosChange(current: UIDevice.current.systemVersion) {
                        let ids = steps.filter { $0.recheckAfterUpdate && store.entry($0.id) != nil }.map(\.id)
                        UpdateBanner(from: from, to: UIDevice.current.systemVersion, count: ids.count,
                                     recheck: { store.recheck(ids); store.acknowledgeIOS(UIDevice.current.systemVersion) },
                                     dismiss: { store.acknowledgeIOS(UIDevice.current.systemVersion) })
                    }
                    if !query.isEmpty {
                        SearchResults(matches: matches, query: query)
                    } else {
                    SituationGuideGrid(guides: content.guides)
                    Text("CHAPTERS").font(.dbLabel).tracking(1).foregroundStyle(DB.textSecondary).padding(.top, DB.Space.s)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(content.chapters) { ch in
                        let chSteps = steps.filter { $0.chapter == ch.id }
                        if !chSteps.isEmpty {
                            NavigationLink(value: ch) { ChapterRow(chapter: ch, done: store.doneCount(in: chSteps), total: chSteps.count) }
                                .buttonStyle(.plain)
                        }
                    }
                    } 
                    if steps.isEmpty { Text("No steps for this level on your iOS version.").foregroundStyle(DB.textSecondary) }
                }.padding(DB.Space.xl) }
            }
            .onAppear { if store.state.lastSeenIOS == nil { store.acknowledgeIOS(UIDevice.current.systemVersion) } }
            .navigationTitle("DeadBolt").navigationBarTitleDisplayMode(.large)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search steps")   // at the top, under the title; the default bottom placement floated over the chapter cards
            .toolbar { ToolbarItemGroup(placement: .topBarTrailing) {
                Button(action: onSettings)  { Label("Settings", systemImage: "gearshape") }
            }
            ToolbarItem(placement: .topBarLeading) {
                Button { path.removeLast(path.count) } label: { Label("Home", systemImage: "house") }
            } }
            .navigationBarBackButtonHidden()
            .navigationDestination(for: Chapter.self) { ch in ChapterView(chapter: ch, steps: steps.filter { $0.chapter == ch.id }) }
            .navigationDestination(for: SituationGuide.self) { SituationGuideView(guide: $0) }
            .navigationDestination(for: StepRoute.self) { StepView(steps: $0.steps, start: $0.start) }
        }
        .onChange(of: store.state.entries) { old, new in
            if let ch = Completion.newlyCompleted(chapters: content.chapters, steps: steps, old: old, new: new) {
                var t = Transaction(); t.disablesAnimations = true   // straight to the main list, no pop animation showing the prior page
                withTransaction(t) { path = NavigationPath([HomeRoute()]) }
                celebrating = ch
            }
        }
        .overlay {
            if let ch = celebrating {
                CelebrationView(chapter: ch, finishedEverything: steps.allSatisfy { store.entry($0.id) != nil }) { celebrating = nil }
                    .transition(.opacity)
            }
        }
    }
}

extension Chapter: Hashable { func hash(into h: inout Hasher) { h.combine(id) } }

struct ChapterRow: View {
    let chapter: Chapter, done: Int, total: Int
    var body: some View {
        HStack(spacing: DB.Space.l) {
            VStack(alignment: .leading, spacing: 2) {
                Text(chapter.title).font(.headline)
                Text(chapter.summary).font(.footnote).foregroundStyle(DB.textSecondary).multilineTextAlignment(.leading)
            }
            Spacer(minLength: DB.Space.s)
            Text("\(done)/\(total)").font(.dbLabel).foregroundStyle(done == total ? DB.accentText : .secondary)
            Image(systemName: done == total ? "checkmark.circle.fill" : "chevron.right").foregroundStyle(DB.accentText).accessibilityHidden(true)
        }
        .padding(DB.Space.l).frame(minHeight: DB.minTarget)
        .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(chapter.title), \(done) of \(total) done")
    }
}

struct ChapterView: View {
    @Environment(ProgressStore.self) private var store
    let chapter: Chapter, steps: [Step]
    var body: some View {
        List(steps) { s in
            NavigationLink(value: StepRoute(steps: steps, start: s)) {
                HStack {
                    Image(systemName: icon(store.entry(s.id)?.status)).font(.system(size: 22)).foregroundStyle(DB.accentText).accessibilityHidden(true)  // fixed size so the text keeps the room at large Dynamic Type
                    Text(s.title)
                }.frame(minHeight: DB.minTarget)
                .accessibilityLabel("\(s.title), \(label(store.entry(s.id)?.status))")
            }.listRowBackground(DB.card)
            .swipeActions(edge: .leading) { Button("Done", systemImage: "checkmark") { mark(s, .done) }.tint(DB.accentFill) }
            .swipeActions(edge: .trailing) {
                Button("Skip", systemImage: "arrow.uturn.forward") { mark(s, .skipped) }.tint(.gray)
                Button("N/A", systemImage: "minus.circle") { mark(s, .notApplicable) }.tint(.indigo)
            }
            .contextMenu {
                Button("Mark done", systemImage: "checkmark") { mark(s, .done) }
                Button("Skip", systemImage: "arrow.uturn.forward") { mark(s, .skipped) }
                Button("Doesn't apply", systemImage: "minus.circle") { mark(s, .notApplicable) }
                if store.entry(s.id) != nil { Button("Clear", systemImage: "circle") { store.restore(s.id, to: nil) } }
            }
        }
        .scrollContentBackground(.hidden).background(DB.paper)
        .navigationTitle(chapter.title).navigationBarTitleDisplayMode(.inline)
    }
    private func mark(_ s: Step, _ status: ProgressStore.Status) { store.mark(s.id, status, ios: UIDevice.current.systemVersion) }

    private func icon(_ s: ProgressStore.Status?) -> String {
        switch s { case .done: "checkmark.circle.fill"; case .skipped: "arrow.uturn.forward.circle"; case .notApplicable: "minus.circle"; case nil: "circle" }
    }
    private func label(_ s: ProgressStore.Status?) -> String {
        switch s { case .done: "done"; case .skipped: "skipped"; case .notApplicable: "doesn't apply"; case nil: "not done" }
    }
}

struct UpdateBanner: View {
    let from: String, to: String, count: Int
    let recheck: () -> Void, dismiss: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: DB.Space.s) {
            Text("iOS changed from \(from) to \(to)").font(.headline)
            Text(count > 0 ? "Settings sometimes move or reset after an update. \(count) of your finished steps are worth a second look." : "Settings sometimes move or reset after an update. Nothing you've finished needs a re-check.")
                .font(.footnote).foregroundStyle(DB.textSecondary)
            HStack(spacing: DB.Space.s) {
                if count > 0 { Button("Re-check \(count)", action: recheck).buttonStyle(DBButtonStyle()) }
                Button("Dismiss", action: dismiss).buttonStyle(DBButtonStyle(kind: .secondary))
            }
        }
        .padding(DB.Space.l).background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
        .overlay(RoundedRectangle(cornerRadius: DB.Radius.card).stroke(DB.attention, lineWidth: 1))
        .accessibilityElement(children: .contain)
    }
}

struct SearchResults: View {
    let matches: [Step], query: String
    var body: some View {
        if matches.isEmpty {
            VStack(spacing: DB.Space.s) {
                Image(systemName: "magnifyingglass").font(.largeTitle).foregroundStyle(DB.textSecondary).accessibilityHidden(true)
                Text("No steps match \"\(query)\"").font(.headline)
                Text("Try a setting name like Face ID, Safari or AirDrop.").font(.footnote).foregroundStyle(DB.textSecondary)
            }.frame(maxWidth: .infinity).padding(.top, DB.Space.xxl)
        } else {
            ForEach(matches) { s in
                NavigationLink(value: StepRoute(steps: matches, start: s)) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(s.title).font(.headline).multilineTextAlignment(.leading)
                        Text(s.path(forMajor: Device.ios.major).joined(separator: " › ")).font(.caption).foregroundStyle(DB.textSecondary)
                    }.frame(maxWidth: .infinity, minHeight: DB.minTarget, alignment: .leading)
                    .padding(DB.Space.l).background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
                }.buttonStyle(.plain)
            }
        }
    }
}

struct CarryOverNote: View {
    let count: Int
    let dismiss: () -> Void
    var body: some View {
        VStack(alignment: .leading, spacing: DB.Space.s) {
            Label("Kept from before", systemImage: "arrow.triangle.2.circlepath").font(.headline)
            Text("\(count == 1 ? "1 step you marked done is" : "\(count) steps you marked done are") carried over as a guide. DeadBolt can't confirm your settings, so double-check anything that matters.")
                .font(.footnote).foregroundStyle(DB.textSecondary)
            Button("Got it", action: dismiss).buttonStyle(DBButtonStyle(kind: .secondary))
        }
        .padding(DB.Space.l).background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
        .overlay(RoundedRectangle(cornerRadius: DB.Radius.card).stroke(DB.accentFill, lineWidth: 1))
        .accessibilityElement(children: .contain)
    }
}
