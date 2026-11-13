import SwiftUI

/// The situation guides on Home, right under the Next card: one row that scrolls sideways, so chapters stay
/// on the first screen. At accessibility text sizes it becomes a plain column.
struct SituationGuideStrip: View {
    let guides: [SituationGuide]
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !guides.isEmpty {
            VStack(alignment: .leading, spacing: DB.Space.m) {
                Text("Situation guides").font(.dbSection).tracking(-0.5).accessibilityAddTraits(.isHeader)
                if typeSize.isAccessibilitySize {
                    VStack(spacing: DB.Space.s) { chips }
                } else {
                    ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: DB.Space.s) { chips } }
                        .contentMargins(.horizontal, DB.Space.xl, for: .scrollContent)
                        .padding(.horizontal, -DB.Space.xl)   // the row runs to the screen edges; the next chip peeks in
                }
            }
        }
    }

    private var chips: some View {
        ForEach(guides) { g in
            NavigationLink(value: g) { SituationGuideChip(guide: g, fills: typeSize.isAccessibilitySize) }.buttonStyle(DBPressStyle())
        }
    }
}

struct SituationGuideChip: View {
    let guide: SituationGuide
    var fills = false

    var body: some View {
        HStack(spacing: DB.Space.s) {
            Image(systemName: guide.symbol).font(.subheadline.weight(.semibold)).foregroundStyle(DB.accent)
                .frame(width: 32, height: 32)
                .background(DB.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: DB.Radius.tile))
                .accessibilityHidden(true)
            Text(guide.title).font(.subheadline.weight(.semibold)).multilineTextAlignment(.leading)
        }
        .padding(.leading, DB.Space.s).padding(.trailing, DB.Space.l).padding(.vertical, DB.Space.s)
        .frame(maxWidth: fills ? .infinity : nil, minHeight: DB.minTarget + DB.Space.s, alignment: .leading)
        .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.chip + DB.Space.xs))
        .contentShape(RoundedRectangle(cornerRadius: DB.Radius.chip + DB.Space.xs))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(guide.title). \(guide.summary)\(guide.notLegalAdvice ? " Not legal advice." : "")")
        .accessibilityAddTraits(.isButton)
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
            ScrollView { VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: DB.Space.m) {
                    Text("SITUATION GUIDE").font(.dbLabel).tracking(1).foregroundStyle(DB.onHeaderMuted)
                    Text(guide.title).font(.dbDisplay(.title)).tracking(-1).foregroundStyle(DB.onHeader).accessibilityAddTraits(.isHeader)
                    if guide.showsProgress {
                        Pips(handled: steps.map { store.entry($0.id) != nil }, onHeader: true).padding(.top, DB.Space.xs)
                        Text("\(store.doneCount(in: steps)) of \(steps.count) steps handled").font(.subheadline.weight(.semibold)).foregroundStyle(DB.onHeader)
                    }
                }
                .dbHeader()
                VStack(alignment: .leading, spacing: DB.Space.l) {
                Text(guide.intro)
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
                VStack(spacing: DB.Space.m) {
                    ForEach(steps) { s in
                        NavigationLink(value: StepRoute(steps: steps, start: s, showsProgress: guide.showsProgress)) { GuideStepRow(step: s, status: guide.showsProgress ? store.entry(s.id)?.status : nil, showsStatus: guide.showsProgress, userLevel: store.level) }
                            .buttonStyle(DBPressStyle())
                    }
                }
                if steps.isEmpty { Text("None of these steps apply to your iOS version.").foregroundStyle(DB.textSecondary) }
                }
                .dbSheet()
            } }
        }
        .navigationBarTitleDisplayMode(.inline).dbHeaderBar()
    }
}

private struct GuideStepRow: View {
    let step: Step
    let status: ProgressStore.Status?
    let showsStatus: Bool   // false in guides that hide progress: no done/skipped icon, nothing spoken about it
    let userLevel: Level?

    /// Steps from a stricter level than the user picked get a label, so it's clear the guide adds them.
    private var levelNote: String? {
        guard let userLevel, step.level > userLevel.rawValue else { return nil }
        return step.stepLevel.name.uppercased()
    }

    var body: some View {
        HStack(spacing: DB.Space.m) {
            if showsStatus { Image(systemName: icon).font(.system(size: 22)).foregroundStyle(DB.accentText).accessibilityHidden(true) }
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
        var text = showsStatus ? "\(step.title), \(label)" : step.title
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
