#if DEBUG
import SwiftUI

// Direction B, "Key Cuts": a locksmith's ledger. Every handled step is one cut in a key; chapters read as an
// index; hairlines instead of cards; New York for headings, SF Mono for the data.

private extension Font {
    static func ledger(_ style: Font.TextStyle, _ weight: Font.Weight = .bold) -> Font { .system(style, design: .serif).weight(weight) }
}
private let rule = Color.primary.opacity(0.16)
private let buttonRadius: CGFloat = 8   // B's shape rule: buttons 8, nothing else rounded

/// A key whose blade has one position per step; handled steps are cut. `breaks` are the positions where a
/// new chapter starts, `current` gets a caret under it.
struct KeyCuts: View {
    let handled: [Bool]
    var current: Int? = nil
    var breaks: [Int] = []
    var maxUnit: CGFloat = 16

    var body: some View {
        GeometryReader { g in
            let bow = g.size.height - 10, blade = bow * 0.5, top = (bow - blade) / 2, tip = blade * 0.6
            let x0 = bow + 4
            let u = min(maxUnit, (g.size.width - x0 - tip) / CGFloat(max(handled.count, 1)))
            let end = x0 + u * CGFloat(handled.count)
            Path { p in
                p.addEllipse(in: CGRect(x: 0, y: 0, width: bow, height: bow))
                p.addEllipse(in: CGRect(x: bow * 0.2, y: bow * 0.34, width: bow * 0.32, height: bow * 0.32))   // hole in the bow
            }
            .fill(DB.accent, style: FillStyle(eoFill: true))
            Path { p in
                p.move(to: CGPoint(x: bow * 0.85, y: top))
                p.addLine(to: CGPoint(x: x0, y: top))
                for (i, h) in handled.enumerated() {
                    let x = x0 + u * CGFloat(i)
                    if h { p.addLine(to: CGPoint(x: x + u * 0.12, y: top)); p.addLine(to: CGPoint(x: x + u / 2, y: top + blade * 0.7)); p.addLine(to: CGPoint(x: x + u * 0.88, y: top)) }
                    p.addLine(to: CGPoint(x: x + u, y: top))
                }
                p.addLine(to: CGPoint(x: end + tip, y: top + blade * 0.7))
                p.addLine(to: CGPoint(x: end + tip * 0.6, y: top + blade))
                p.addLine(to: CGPoint(x: bow * 0.85, y: top + blade))
                p.closeSubpath()
            }
            .fill(DB.accent)
            Path { p in
                for b in breaks where b > 0 { p.addRect(CGRect(x: x0 + u * CGFloat(b) - 0.75, y: top + blade + 3, width: 1.5, height: 6)) }
            }
            .fill(Color.primary.opacity(0.4))
            if let c = current {
                Path { p in
                    let x = x0 + u * (CGFloat(c) + 0.5), y = top + blade + 3
                    p.move(to: CGPoint(x: x, y: y)); p.addLine(to: CGPoint(x: x + 5, y: y + 7)); p.addLine(to: CGPoint(x: x - 5, y: y + 7)); p.closeSubpath()
                }
                .fill(Color.primary)
            }
        }
        .accessibilityHidden(true)   // the count beside it says the same thing
    }
}

struct HomeB: View {
    let model: ExploreModel
    @Binding var path: NavigationPath
    @State private var query = ""

    private var matches: [Step] {
        model.steps.filter { $0.title.localizedCaseInsensitiveContains(query) || $0.why.localizedCaseInsensitiveContains(query) || $0.path(forMajor: Device.ios.major).joined(separator: " ").localizedCaseInsensitiveContains(query) }
    }
    private var breaks: [Int] { model.chapters.reduce(into: [0]) { $0.append(($0.last ?? 0) + $1.steps.count) }.dropLast() }

    var body: some View {
        ScrollView {
            if !query.isEmpty {
                LazyVStack(alignment: .leading, spacing: DB.Space.l) { SearchResults(matches: matches, query: query) }.padding(DB.Space.xl)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    Text(model.levelLine).font(.dbLabel).foregroundStyle(DB.accentText)
                    Text("\(model.handled) of \(model.steps.count) steps handled").font(.ledger(.title)).padding(.top, DB.Space.xs)
                    KeyCuts(handled: model.chapters.flatMap(\.handled), breaks: Array(breaks)).frame(height: 46).padding(.top, DB.Space.l)
                    Text("One cut per step. Marks under the key are chapters.").font(.footnote).foregroundStyle(DB.textSecondary).padding(.top, DB.Space.xs)

                    Rectangle().fill(Color.primary).frame(height: 2).padding(.top, DB.Space.xl)
                    ForEach(Array(model.chapters.enumerated()), id: \.element.id) { i, ch in
                        NavigationLink(value: ch.chapter) { chapterRow(i + 1, ch) }.buttonStyle(.plain)
                        Rectangle().fill(rule).frame(height: 1)
                    }

                    Text("Situation guides").font(.ledger(.title2)).padding(.top, DB.Space.xxl).accessibilityAddTraits(.isHeader)
                    Rectangle().fill(Color.primary).frame(height: 2).padding(.top, DB.Space.m)
                    ForEach(ContentStore.shared.guides) { g in
                        NavigationLink(value: g) { guideRow(g) }.buttonStyle(.plain)
                        Rectangle().fill(rule).frame(height: 1)
                    }
                }
                .padding(.horizontal, DB.Space.xl).padding(.top, DB.Space.m).padding(.bottom, DB.Space.xl)
            }
        }
        .background(DB.paper)
        .navigationTitle("DeadBolt").navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search steps")
        .safeAreaInset(edge: .bottom) { if query.isEmpty { nextBar } }
    }

    private func chapterRow(_ n: Int, _ ch: ExploreModel.ChapterProgress) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: DB.Space.m) {
            Text(String(format: "%02d", n)).font(.footnote.monospaced()).foregroundStyle(DB.textSecondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(ch.chapter.title).font(.ledger(.title3, .semibold))
                Text(ch.chapter.summary).font(.footnote).foregroundStyle(DB.textSecondary).multilineTextAlignment(.leading)
            }
            Spacer(minLength: DB.Space.s)
            if ch.complete { Image(systemName: "checkmark").font(.footnote.weight(.bold)).foregroundStyle(DB.accentText).accessibilityHidden(true) }
            Text("\(ch.count)/\(ch.steps.count)").font(.subheadline.monospaced().weight(ch.complete ? .bold : .regular))
                .foregroundStyle(ch.complete ? DB.accentText : Color.primary)
        }
        .padding(.vertical, DB.Space.m).frame(minHeight: DB.minTarget).contentShape(Rectangle())
        .accessibilityElement(children: .combine).accessibilityLabel("\(ch.chapter.title), \(ch.count) of \(ch.steps.count) done")
    }

    private func guideRow(_ g: SituationGuide) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: DB.Space.m) {
            VStack(alignment: .leading, spacing: 2) {
                Text(g.title).font(.ledger(.title3, .semibold)).multilineTextAlignment(.leading)
                Text(g.notLegalAdvice ? g.summary + " Not legal advice." : g.summary).font(.footnote).foregroundStyle(DB.textSecondary).multilineTextAlignment(.leading)
            }
            Spacer(minLength: DB.Space.s)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(DB.textSecondary).accessibilityHidden(true)
        }
        .padding(.vertical, DB.Space.m).frame(minHeight: DB.minTarget).contentShape(Rectangle())
        .accessibilityElement(children: .combine).accessibilityHint("Opens the guide")
    }

    /// The one filled button on the screen, pinned: it always opens the first step not handled yet.
    @ViewBuilder private var nextBar: some View {
        if let next = model.next, let route = model.nextRoute {
            VStack(spacing: 0) {
                Rectangle().fill(rule).frame(height: 1)
                HStack(spacing: DB.Space.l) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("NEXT · \(model.nextPosition.uppercased())").font(.dbLabel).foregroundStyle(DB.textSecondary)
                        Text(next.title).font(.subheadline.weight(.semibold)).lineLimit(2)
                    }
                    Spacer(minLength: 0)
                    Button("Continue") { path.append(route) }
                        .font(.headline).foregroundStyle(.white).padding(.horizontal, DB.Space.xl).frame(minHeight: 48)
                        .background(DB.accentFill, in: RoundedRectangle(cornerRadius: buttonRadius))
                }
                .padding(.horizontal, DB.Space.xl).padding(.vertical, DB.Space.m)
            }
            .background(DB.paper)
        }
    }
}

struct StepB: View {
    let ctx: StepContext

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(ctx.chapterTitle.uppercased()) · \(ctx.counter)").font(.dbLabel).foregroundStyle(DB.accentText)
                KeyCuts(handled: ctx.handled, current: ctx.index).frame(height: 40).padding(.top, DB.Space.m)
                Text(ctx.step.title).font(.ledger(.title)).padding(.top, DB.Space.l).accessibilityAddTraits(.isHeader)
                Text(ctx.step.why).padding(.top, DB.Space.m)

                Rectangle().fill(Color.primary).frame(height: 2).padding(.top, DB.Space.xl)
                if ctx.step.kind == .setting {
                    entry("WHERE") {
                        VStack(alignment: .leading, spacing: DB.Space.s) {
                            ForEach(Array(ctx.path.enumerated()), id: \.offset) { i, p in
                                let last = i == ctx.path.count - 1
                                HStack(alignment: .firstTextBaseline, spacing: DB.Space.s) {
                                    Text(i == 0 ? " " : "›").foregroundStyle(DB.textSecondary)
                                    Text(p).fontWeight(last ? .bold : .regular).foregroundStyle(last ? DB.accentText : Color.primary)
                                }
                            }
                        }
                        .font(.subheadline.monospaced())
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(ctx.path.first == "Settings" ? "In Settings: " + ctx.path.dropFirst().joined(separator: ", then ") : ctx.path.joined(separator: ", then "))
                    }
                } else {
                    entry("WHERE") { Text(ctx.step.kind == .offDevice ? "Done outside Settings" : "Good to know").font(.subheadline.weight(.semibold)) }
                }
                entry("STEPS") {
                    ExploreInstructions(items: ctx.step.instructions) { n in Text("\(n)").font(.subheadline.monospaced().bold()).foregroundStyle(DB.accentText) }
                }
                if let t = ctx.step.tradeoff { entry("TRADE-OFF") { Text(t).accessibilityLabel("Trade-off: \(t)") } }
                if let n = ctx.note { entry("NOTE") { Text(n).font(.footnote).foregroundStyle(DB.textSecondary) } }
            }
            .padding(DB.Space.xl)
        }
        .background(DB.paper)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: DB.Space.xs) {
                Button { ctx.record(.done) } label: {
                    Text("Done").font(.headline).foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 52)
                        .background(DB.accentFill, in: RoundedRectangle(cornerRadius: buttonRadius))
                }
                HStack(spacing: 0) {
                    Button("Skip") { ctx.record(.skipped) }.frame(maxWidth: .infinity, minHeight: DB.minTarget)
                    Rectangle().fill(rule).frame(width: 1, height: 20)
                    Button("Doesn't apply") { ctx.record(.notApplicable) }.frame(maxWidth: .infinity, minHeight: DB.minTarget)
                }
                .font(.subheadline.weight(.semibold)).foregroundStyle(DB.accentText)
            }
            .padding(.horizontal, DB.Space.xl).padding(.vertical, DB.Space.m).background(DB.paper)
        }
    }

    /// One ledger line: a mono label in the margin, the content beside it, a hairline under it.
    private func entry<C: View>(_ label: String, @ViewBuilder content: () -> C) -> some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: DB.Space.m) {
                Text(label).font(.dbLabel).foregroundStyle(DB.textSecondary).frame(width: 76, alignment: .leading).accessibilityHidden(true)
                content().frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, DB.Space.l)
            Rectangle().fill(rule).frame(height: 1)
        }
    }
}
#endif
