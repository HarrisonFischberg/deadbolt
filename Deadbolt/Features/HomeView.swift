import SwiftUI

struct HomeView: View {
    @Environment(ProgressStore.self) private var store
    @State private var changingLevel = false
    private let content = ContentStore.shared

    private var level: Level { store.level ?? .everyday }
    private var steps: [Step] { content.steps(level: level, ios: Device.ios) }

    var body: some View {
        NavigationStack {
            ZStack { DB.paper.ignoresSafeArea()
                ScrollView { VStack(alignment: .leading, spacing: DB.Space.l) {
                    Text("\(level.name.uppercased()) · iOS \(UIDevice.current.systemVersion)").font(.dbLabel).foregroundStyle(DB.accentText)
                    BoltProgress(done: store.doneCount(in: steps), total: steps.count)
                    Text("\(store.doneCount(in: steps)) of \(steps.count) steps handled").font(.subheadline).foregroundStyle(.secondary)
                    ForEach(content.chapters) { ch in
                        let chSteps = steps.filter { $0.chapter == ch.id }
                        if !chSteps.isEmpty {
                            NavigationLink(value: ch) { ChapterRow(chapter: ch, done: store.doneCount(in: chSteps), total: chSteps.count) }
                                .buttonStyle(.plain)
                        }
                    }
                    if steps.isEmpty { Text("No steps for this level on your iOS version.").foregroundStyle(.secondary) }
                }.padding(DB.Space.xl) }
            }
            .navigationTitle("DeadBolt").navigationBarTitleDisplayMode(.large)
            .toolbar { ToolbarItem(placement: .topBarTrailing) {
                Button { changingLevel = true } label: { Label("Change level", systemImage: "slider.horizontal.3") }
            } }
            .navigationDestination(for: Chapter.self) { ch in ChapterView(chapter: ch, steps: steps.filter { $0.chapter == ch.id }) }
            .sheet(isPresented: $changingLevel) { LevelPickerView(initial: level, isChanging: true) { changingLevel = false } }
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
                Text(chapter.summary).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.leading)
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
            NavigationLink { StepView(steps: steps, start: s) } label: {
                HStack {
                    Image(systemName: icon(store.entry(s.id)?.status)).foregroundStyle(DB.accentText).accessibilityHidden(true)
                    Text(s.title)
                }.frame(minHeight: DB.minTarget)
                .accessibilityLabel("\(s.title), \(label(store.entry(s.id)?.status))")
            }.listRowBackground(DB.card)
        }
        .scrollContentBackground(.hidden).background(DB.paper)
        .navigationTitle(chapter.title).navigationBarTitleDisplayMode(.inline)
    }
    private func icon(_ s: ProgressStore.Status?) -> String {
        switch s { case .done: "checkmark.circle.fill"; case .skipped: "arrow.uturn.forward.circle"; case .notApplicable: "minus.circle"; case nil: "circle" }
    }
    private func label(_ s: ProgressStore.Status?) -> String {
        switch s { case .done: "done"; case .skipped: "skipped"; case .notApplicable: "doesn't apply"; case nil: "not done" }
    }
}
