import SwiftUI

/// The "Situation guides" cards on Home: two columns, one column at accessibility text sizes.
struct SituationGuideGrid: View {
    let guides: [SituationGuide]
    @Environment(\.dynamicTypeSize) private var typeSize

    private var rows: [[SituationGuide]] {
        let perRow = typeSize.isAccessibilitySize ? 1 : 2
        return stride(from: 0, to: guides.count, by: perRow).map { Array(guides[$0..<min($0 + perRow, guides.count)]) }
    }

    var body: some View {
        if !guides.isEmpty {
            VStack(alignment: .leading, spacing: DB.Space.m) {
                Text("SITUATION GUIDES").font(.dbLabel).tracking(1).foregroundStyle(DB.textSecondary)
                    .accessibilityAddTraits(.isHeader)
                Grid(horizontalSpacing: DB.Space.m, verticalSpacing: DB.Space.m) {
                    ForEach(rows, id: \.first?.id) { row in
                        GridRow {
                            ForEach(row) { g in
                                NavigationLink(value: g) { SituationGuideCard(guide: g) }.buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(.top, DB.Space.s)
        }
    }
}

struct SituationGuideCard: View {
    let guide: SituationGuide
    var body: some View {
        VStack(alignment: .leading, spacing: DB.Space.s) {
            Image(systemName: guide.symbol).font(.title2.weight(.semibold)).foregroundStyle(DB.accent)
                .frame(width: 44, height: 44)
                .background(DB.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: DB.Radius.chip))
                .accessibilityHidden(true)
            Text(guide.title).font(.headline).multilineTextAlignment(.leading)
            Text(guide.summary).font(.footnote).foregroundStyle(DB.textSecondary).multilineTextAlignment(.leading)
            if guide.notLegalAdvice {
                Text("NOT LEGAL ADVICE").font(.caption2.monospaced().weight(.semibold)).tracking(0.5).foregroundStyle(DB.textSecondary)
            }
        }
        .padding(DB.Space.l)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)   // cards in a row share one height
        .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
        .contentShape(RoundedRectangle(cornerRadius: DB.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the guide")
    }
}

/// One guide: why it matters, any caution, then its steps in order.
struct SituationGuideView: View {
    @Environment(ProgressStore.self) private var store
    let guide: SituationGuide
    private var steps: [Step] { ContentStore.shared.steps(for: guide, ios: Device.ios) }

    var body: some View {
        ZStack { DB.paper.ignoresSafeArea()
            ScrollView { VStack(alignment: .leading, spacing: DB.Space.l) {
                Text("SITUATION GUIDE").font(.dbLabel).tracking(1).foregroundStyle(DB.accentText)
                Text(guide.title).font(.dbDisplay(.title)).tracking(-1).accessibilityAddTraits(.isHeader)
                Text(guide.intro).foregroundStyle(DB.textSecondary)
                if let caution = guide.caution {
                    Label(caution, systemImage: "exclamationmark.triangle").font(.subheadline)
                        .padding(DB.Space.l).frame(maxWidth: .infinity, alignment: .leading)
                        .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
                        .overlay(RoundedRectangle(cornerRadius: DB.Radius.card).stroke(DB.attention, lineWidth: 1.5))
                }
                if guide.notLegalAdvice {
                    Label("General information, not legal advice. Laws differ from place to place.", systemImage: "info.circle")
                        .font(.footnote).foregroundStyle(DB.textSecondary)
                }
                if guide.showsProgress {
                    BoltProgress(done: store.doneCount(in: steps), total: steps.count)
                    Text("\(store.doneCount(in: steps)) of \(steps.count) steps handled").font(.subheadline).foregroundStyle(DB.textSecondary)
                }
                VStack(spacing: DB.Space.m) {
                    ForEach(steps) { s in
                        NavigationLink(value: StepRoute(steps: steps, start: s)) { GuideStepRow(step: s, status: store.entry(s.id)?.status, userLevel: store.level) }
                            .buttonStyle(.plain)
                    }
                }
                if steps.isEmpty { Text("None of these steps apply to your iOS version.").foregroundStyle(DB.textSecondary) }
            }.padding(DB.Space.xl) }
        }
        .navigationTitle(guide.title).navigationBarTitleDisplayMode(.inline)
    }
}

private struct GuideStepRow: View {
    let step: Step
    let status: ProgressStore.Status?
    let userLevel: Level?

    /// Steps from a stricter level than the user picked get a label, so it's clear the guide adds them.
    private var levelNote: String? {
        guard let userLevel, step.level > userLevel.rawValue else { return nil }
        return step.stepLevel.name.uppercased()
    }

    var body: some View {
        HStack(spacing: DB.Space.m) {
            Image(systemName: icon).font(.system(size: 22)).foregroundStyle(DB.accentText).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(step.title).font(.headline).multilineTextAlignment(.leading)
                if let levelNote { Text(levelNote).font(.caption2.monospaced().weight(.semibold)).foregroundStyle(DB.textSecondary) }
            }
            Spacer(minLength: DB.Space.s)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(DB.textSecondary).accessibilityHidden(true)
        }
        .padding(DB.Space.l).frame(maxWidth: .infinity, minHeight: DB.minTarget, alignment: .leading)
        .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
        .contentShape(RoundedRectangle(cornerRadius: DB.Radius.card))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(spokenLabel)
    }

    private var spokenLabel: String {
        var text = "\(step.title), \(label)"
        if step.level > (userLevel?.rawValue ?? 3) { text += ", from the \(step.stepLevel.name) level" }
        return text
    }

    private var icon: String {
        switch status { case .done: "checkmark.circle.fill"; case .skipped: "arrow.uturn.forward.circle"; case .notApplicable: "minus.circle"; case nil: "circle" }
    }
    private var label: String {
        switch status { case .done: "done"; case .skipped: "skipped"; case .notApplicable: "doesn't apply"; case nil: "not done" }
    }
}
