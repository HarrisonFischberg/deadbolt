import SwiftUI

struct HomeView: View {
    @Environment(ProgressStore.self) private var store
    @Binding var path: NavigationPath   // the shared stack owned by RootView: [Home, ...]
    let onSettings: () -> Void
    @State private var query = ""
    @ScaledMetric(relativeTo: .largeTitle) private var bigCount: CGFloat = 84
    private let content = ContentStore.shared

    private var level: Level { store.level ?? .everyday }
    private var steps: [Step] { content.steps(level: level, ios: Device.ios) }

    private var matches: [Step] {
        steps.filter { $0.title.localizedCaseInsensitiveContains(query) || $0.why.localizedCaseInsensitiveContains(query) || $0.path(forMajor: Device.ios.major).joined(separator: " ").localizedCaseInsensitiveContains(query) }
    }

    private var handled: Int { store.doneCount(in: steps) }
    /// Chapters that have steps at this level, with which of those steps are handled.
    private var chapters: [(chapter: Chapter, steps: [Step])] {
        content.chapters.map { ch in (ch, steps.filter { $0.chapter == ch.id }) }.filter { !$0.steps.isEmpty }
    }
    /// The first step not handled yet, with its chapter's steps so Step can move through them.
    private var next: (step: Step, chapter: Chapter, steps: [Step])? {
        guard let s = steps.first(where: { store.entry($0.id) == nil }),
              let ch = chapters.first(where: { $0.chapter.id == s.chapter }) else { return nil }
        return (s, ch.chapter, ch.steps)
    }

    var body: some View {
        Group {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if query.isEmpty { hero } else {
                        Text(matches.count == 1 ? "1 STEP FOUND" : "\(matches.count) STEPS FOUND").font(.dbLabel).foregroundStyle(DB.onHeaderMuted)
                            .dbHeader(bottom: DB.Space.l)
                    }
                    LazyVStack(alignment: .leading, spacing: DB.Space.xl) {
                        if !query.isEmpty {
                            LazyVStack(alignment: .leading, spacing: DB.Space.l) { SearchResults(matches: matches, query: query) }.padding(.top, DB.Space.xl)
                        } else if steps.isEmpty {
                            Text("No steps for this level on your iOS version.").foregroundStyle(DB.textSecondary).padding(.top, DB.Space.xl)
                        } else {
                            nextCard.padding(.top, -48)   // sits half on the header
                            if let n = store.carriedOverNote {
                                CarryOverNote(count: n) { dbAnimate { store.carriedOverNote = nil } }
                            }
                            if let from = store.iosChange(current: UIDevice.current.systemVersion) {
                                let ids = steps.filter { $0.recheckAfterUpdate && store.entry($0.id) != nil }.map(\.id)
                                UpdateBanner(from: from, to: UIDevice.current.systemVersion, count: ids.count,
                                             recheck: { dbAnimate { store.recheck(ids); store.acknowledgeIOS(UIDevice.current.systemVersion) } },
                                             dismiss: { dbAnimate { store.acknowledgeIOS(UIDevice.current.systemVersion) } })
                            }
                            SituationGuideStrip(guides: content.guides)
                            VStack(alignment: .leading, spacing: DB.Space.m) {
                                Text("Chapters").font(.dbSection).tracking(-0.5).accessibilityAddTraits(.isHeader)
                                VStack(spacing: 0) {
                                    ForEach(Array(chapters.enumerated()), id: \.element.chapter.id) { i, ch in
                                        if i > 0 { Divider().padding(.leading, DB.Space.l) }
                                        NavigationLink(value: ch.chapter) { ChapterRow(chapter: ch.chapter, handled: ch.steps.map { store.entry($0.id) != nil }) }
                                            .buttonStyle(DBPressStyle(row: true))
                                    }
                                }
                                .background(DB.card).clipShape(RoundedRectangle(cornerRadius: DB.Radius.card))   // clipped so a pressed row's tint keeps the corners
                            }
                        }
                    }
                    .padding(.horizontal, DB.Space.xl).padding(.bottom, DB.Space.xxl)
                }
            }
            .background(DB.paper)
            .scrollDismissesKeyboard(.interactively)   // search results aren't hidden behind the keyboard
            .onAppear { if store.state.lastSeenIOS == nil { store.acknowledgeIOS(UIDevice.current.systemVersion) } }
            .navigationTitle("DeadBolt").navigationBarTitleDisplayMode(.inline).dbHeaderBar()
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search steps")   // at the top, under the title; the default bottom placement floated over the chapter cards
            .toolbar { ToolbarItemGroup(placement: .topBarTrailing) {
                Button(action: onSettings)  { Label("Settings", systemImage: "gearshape") }
            }
            ToolbarItem(placement: .topBarLeading) {
                Button { path.removeLast(path.count) } label: { Label("Change level", systemImage: "slider.horizontal.3") }
            } }
            .navigationBarBackButtonHidden()
            .navigationDestination(for: Chapter.self) { ch in ChapterView(chapter: ch, steps: steps.filter { $0.chapter == ch.id }) }
            .navigationDestination(for: SituationGuide.self) { SituationGuideView(guide: $0) }
            .navigationDestination(for: StepRoute.self) { StepView(steps: $0.steps, start: $0.start, showsProgress: $0.showsProgress) }
        }
    }

    /// The count in heavy type beside the shield that fills with it. The shield drops out before the text is squeezed.
    private var hero: some View {
        let count = VStack(alignment: .leading, spacing: 0) {
            Text("\(level.name.uppercased()) · iOS \(UIDevice.current.systemVersion)").font(.dbLabel).foregroundStyle(DB.onHeaderMuted)
            Text("\(handled)").font(.system(size: bigCount, weight: .black)).tracking(-3).foregroundStyle(DB.onHeader)
            Text("of \(steps.count) steps handled").font(.title3.weight(.semibold)).foregroundStyle(DB.onHeader)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(level.name) level, iOS \(UIDevice.current.systemVersion). \(handled) of \(steps.count) steps handled")
        let fraction = Double(handled) / Double(max(steps.count, 1))
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .center) { count.fixedSize(); Spacer(minLength: DB.Space.l); ShieldGauge(fraction: fraction) }
            HStack(alignment: .center) { count.fixedSize(); Spacer(minLength: DB.Space.l); ShieldGauge(fraction: fraction, width: 84) }
            count
        }
        .dbHeader(bottom: 72)
    }

    /// The only filled button on Home: opens the first step not handled yet.
    private var nextCard: some View {
        VStack(alignment: .leading, spacing: DB.Space.m) {
            if let next {
                let position = (next.steps.firstIndex(of: next.step) ?? 0) + 1
                VStack(alignment: .leading, spacing: DB.Space.xs) {
                    Text("NEXT · STEP \(position) OF \(next.steps.count)").font(.dbLabel).foregroundStyle(DB.accentText)
                    Text(next.step.title).font(.title3.weight(.bold))
                    Text(next.chapter.title).font(.footnote).foregroundStyle(DB.textSecondary)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Next: \(next.step.title). Step \(position) of \(next.steps.count) in \(next.chapter.title)")
                Button("Continue") { path.append(StepRoute(steps: next.steps, start: next.step)) }.buttonStyle(DBButtonStyle())
            } else {
                Text("Every step handled").font(.title3.weight(.bold)).accessibilityAddTraits(.isHeader)
                Text("This is your own record. DeadBolt can't see or confirm your settings.").font(.footnote).foregroundStyle(DB.textSecondary)
            }
        }
        .padding(DB.Space.l).frame(maxWidth: .infinity, alignment: .leading)
        .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
        .dbRaised()
    }
}

extension Chapter: Hashable { func hash(into h: inout Hasher) { h.combine(id) } }

/// A chapter in Home's grouped card: title, a pip per step, the count.
struct ChapterRow: View {
    let chapter: Chapter, handled: [Bool]
    private var done: Int { handled.filter { $0 }.count }
    var body: some View {
        HStack(spacing: DB.Space.m) {
            VStack(alignment: .leading, spacing: DB.Space.s) {
                Text(chapter.title).font(.headline).multilineTextAlignment(.leading)
                Pips(handled: handled)
            }
            Spacer(minLength: DB.Space.s)
            Text("\(done)/\(handled.count)").font(.dbLabel).foregroundStyle(done == handled.count ? DB.accentText : DB.textSecondary)
            Image(systemName: done == handled.count ? "checkmark.shield.fill" : "chevron.right")
                .font(done == handled.count ? .body : .footnote.weight(.semibold))
                .foregroundStyle(done == handled.count ? DB.accentText : DB.textSecondary).frame(width: 22).accessibilityHidden(true)
        }
        .padding(DB.Space.l).frame(minHeight: DB.minTarget).contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(chapter.title), \(done) of \(handled.count) done")
    }
}

struct ChapterView: View {
    @Environment(ProgressStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let chapter: Chapter, steps: [Step]
    @State private var doneMarks = 0   // haptic trigger
    var body: some View {
        List(steps) { s in
            NavigationLink(value: StepRoute(steps: steps, start: s)) {
                HStack {
                    Image(systemName: icon(store.entry(s.id)?.status)).font(.system(size: 22)).foregroundStyle(DB.accentText).accessibilityHidden(true)
                        .contentTransition(.symbolEffect(.replace)).dbAnimation(DB.Motion.select, value: store.entry(s.id)?.status)  // fixed size so the text keeps the room at large Dynamic Type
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
        .contentMargins(.top, DB.Space.l, for: .scrollContent)
        .safeAreaInset(edge: .top, spacing: 0) {
            // Pinned, so at accessibility text sizes it would leave no room for the list: the title moves to the bar instead.
            let handled = steps.map { store.entry($0.id) != nil }
            if !typeSize.isAccessibilitySize { VStack(alignment: .leading, spacing: DB.Space.s) {
                Text("CHAPTER · \(handled.filter { $0 }.count) OF \(steps.count) HANDLED").font(.dbLabel).foregroundStyle(DB.onHeaderMuted)
                Text(chapter.title).font(.dbDisplay(.title)).tracking(-1).foregroundStyle(DB.onHeader).accessibilityAddTraits(.isHeader)
                Text(chapter.summary).font(.subheadline).foregroundStyle(DB.onHeader)
                Pips(handled: handled, onHeader: true).padding(.top, DB.Space.xs)
            }
            .dbHeader(bottom: DB.Space.l) }
        }
        .navigationTitle(typeSize.isAccessibilitySize ? chapter.title : "").navigationBarTitleDisplayMode(.inline).dbHeaderBar()
        .sensoryFeedback(DB.Haptic.done, trigger: doneMarks)
    }
    private func mark(_ s: Step, _ status: ProgressStore.Status) {
        let wasFinished = steps.allSatisfy { store.entry($0.id) != nil }
        store.mark(s.id, status, ios: UIDevice.current.systemVersion)
        // Finishing the chapter plays its haptic from the pop-up, so don't play a second one here.
        if status == .done, wasFinished || !steps.allSatisfy({ store.entry($0.id) != nil }) { doneMarks += 1 }
    }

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
                if count > 0 { Button("Re-check \(count)", action: recheck).buttonStyle(DBButtonStyle(kind: .secondary)) }   // Home's one filled button is Continue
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
                }.buttonStyle(DBPressStyle())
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
