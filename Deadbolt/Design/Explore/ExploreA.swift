#if DEBUG
import SwiftUI

// Direction A, "Keyhole": the app icon becomes the gauge. Indigo header, a shield that fills, one next step.

/// The app icon's shield (store/make_icon.py): flat top, straight sides for 38%, then curves to a point.
struct ShieldShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let c = r.width * 0.12, straight = r.minY + r.height * 0.38, half = r.width / 2
        p.move(to: CGPoint(x: r.minX + c, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - c, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.minY + c), control: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: straight))
        for i in 1...40 { let t = CGFloat(i) / 40; p.addLine(to: CGPoint(x: r.midX + half * (1 - pow(t, 1.8)), y: straight + (r.maxY - straight) * t)) }
        for i in (0..<40).reversed() { let t = CGFloat(i) / 40; p.addLine(to: CGPoint(x: r.midX - half * (1 - pow(t, 1.8)), y: straight + (r.maxY - straight) * t)) }
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + c))
        p.addQuadCurve(to: CGPoint(x: r.minX + c, y: r.minY), control: CGPoint(x: r.minX, y: r.minY))
        p.closeSubpath()
        return p
    }
}

/// The icon's keyhole: a circle with a tapered slot under it. Draw it in a rect about twice as tall as wide.
struct KeyholeShape: Shape {
    func path(in r: CGRect) -> Path {
        let rad = r.width / 2, cy = r.minY + rad
        var p = Path(ellipseIn: CGRect(x: r.minX, y: r.minY, width: r.width, height: r.width))
        p.move(to: CGPoint(x: r.midX - rad * 0.48, y: cy))
        p.addLine(to: CGPoint(x: r.midX + rad * 0.48, y: cy))
        p.addLine(to: CGPoint(x: r.midX + rad * 0.78, y: r.maxY))
        p.addLine(to: CGPoint(x: r.midX - rad * 0.78, y: r.maxY))
        p.closeSubpath()
        return p
    }
}

/// Shield that fills from the bottom as steps are handled. Sits on the indigo header.
struct ShieldGauge: View {
    let fraction: Double
    var width: CGFloat = 124
    var body: some View {
        let h = width * 1.24
        ZStack {
            ShieldShape().fill(.white.opacity(0.22))
            ShieldShape().fill(.white).mask(alignment: .bottom) { Rectangle().frame(height: h * fraction) }
            KeyholeShape().fill(DB.accentFill).frame(width: width * 0.29, height: width * 0.56).offset(y: -h * 0.06)
            ShieldShape().stroke(.white, lineWidth: 2.5)
        }
        .frame(width: width, height: h)
        .dbSpring(value: fraction)
        .accessibilityHidden(true)   // the count next to it says the same thing
    }
}

/// One pip per step in a chapter.
struct Pips: View {
    let handled: [Bool]
    var current: Int? = nil
    var on: Color = DB.accent, off: Color = Color.primary.opacity(0.14)
    var body: some View {
        HStack(spacing: 3) {
            ForEach(Array(handled.enumerated()), id: \.offset) { i, h in
                Capsule().fill(h || i == current ? on : off).frame(maxWidth: 18).frame(height: i == current ? 10 : 5)
            }
        }
        .frame(height: 10)
        .accessibilityHidden(true)
    }
}

struct HomeA: View {
    let model: ExploreModel
    @Binding var path: NavigationPath
    @ScaledMetric(relativeTo: .largeTitle) private var big: CGFloat = 84

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(model.levelLine).font(.dbLabel).foregroundStyle(DB.accentLight)
                        Text("\(model.handled)").font(.system(size: big, weight: .black)).tracking(-3).foregroundStyle(.white)
                        Text("of \(model.steps.count) steps handled").font(.title3.weight(.semibold)).foregroundStyle(.white)
                    }
                    .accessibilityElement(children: .ignore).accessibilityLabel("\(model.level.name) level. \(model.handled) of \(model.steps.count) steps handled")
                    Spacer(minLength: DB.Space.l)
                    ShieldGauge(fraction: Double(model.handled) / Double(max(model.steps.count, 1)))
                }
                .padding(.horizontal, DB.Space.xl).padding(.top, DB.Space.s).padding(.bottom, 72)
                .background(DB.accentFill.padding(.top, -1000))   // runs up under the bar and past overscroll

                VStack(alignment: .leading, spacing: DB.Space.xl) {
                    nextCard.padding(.top, -48)
                    VStack(alignment: .leading, spacing: DB.Space.m) {
                        Text("Chapters").font(.dbDisplay(.title2)).tracking(-0.5).accessibilityAddTraits(.isHeader)
                        grouped(model.chapters) { ch in
                            NavigationLink(value: ch.chapter) { chapterRow(ch) }.buttonStyle(.plain)
                        }
                    }
                    VStack(alignment: .leading, spacing: DB.Space.m) {
                        Text("Situation guides").font(.dbDisplay(.title2)).tracking(-0.5).accessibilityAddTraits(.isHeader)
                        grouped(ContentStore.shared.guides) { g in
                            NavigationLink(value: g) { guideRow(g) }.buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, DB.Space.xl).padding(.bottom, DB.Space.xxl)
            }
        }
        .background(DB.paper)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder private var nextCard: some View {
        VStack(alignment: .leading, spacing: DB.Space.m) {
            if let next = model.next, let route = model.nextRoute, let ch = model.nextChapter {
                VStack(alignment: .leading, spacing: DB.Space.xs) {
                    Text("NEXT · STEP \(model.nextPosition.uppercased())").font(.dbLabel).foregroundStyle(DB.accentText)
                    Text(next.title).font(.title3.weight(.bold))
                    Text(ch.chapter.title).font(.footnote).foregroundStyle(DB.textSecondary)
                }
                Button("Continue") { path.append(route) }.buttonStyle(DBButtonStyle())
            } else {
                Text("Every step handled").font(.title3.weight(.bold))
                Text("This is your own record. DeadBolt can't confirm your settings.").font(.footnote).foregroundStyle(DB.textSecondary)
            }
        }
        .padding(DB.Space.l).frame(maxWidth: .infinity, alignment: .leading)
        .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
        .shadow(color: .black.opacity(0.12), radius: 16, y: 6)
    }

    /// One card holding rows split by hairlines, instead of a card per row.
    private func grouped<T: Identifiable, Row: View>(_ items: [T], @ViewBuilder row: @escaping (T) -> Row) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { i, item in
                if i > 0 { Divider().padding(.leading, DB.Space.l) }
                row(item)
            }
        }
        .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
    }

    private func chapterRow(_ ch: ExploreModel.ChapterProgress) -> some View {
        HStack(spacing: DB.Space.m) {
            VStack(alignment: .leading, spacing: DB.Space.s) {
                Text(ch.chapter.title).font(.headline)
                Pips(handled: ch.handled)
            }
            Spacer(minLength: DB.Space.s)
            Text("\(ch.count)/\(ch.steps.count)").font(.dbLabel).foregroundStyle(ch.complete ? DB.accentText : DB.textSecondary)
            Image(systemName: ch.complete ? "checkmark.shield.fill" : "chevron.right")
                .font(ch.complete ? .body : .footnote.weight(.semibold))
                .foregroundStyle(ch.complete ? DB.accentText : DB.textSecondary).frame(width: 22).accessibilityHidden(true)
        }
        .padding(DB.Space.l).frame(minHeight: DB.minTarget).contentShape(Rectangle())
        .accessibilityElement(children: .combine).accessibilityLabel("\(ch.chapter.title), \(ch.count) of \(ch.steps.count) done")
    }

    private func guideRow(_ g: SituationGuide) -> some View {
        HStack(spacing: DB.Space.m) {
            Image(systemName: g.symbol).font(.body.weight(.semibold)).foregroundStyle(DB.accent)
                .frame(width: 36, height: 36).background(DB.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: DB.Radius.chip - 4))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(g.title).font(.headline).multilineTextAlignment(.leading)
                Text(g.notLegalAdvice ? g.summary + " Not legal advice." : g.summary).font(.footnote).foregroundStyle(DB.textSecondary).multilineTextAlignment(.leading)
            }
            Spacer(minLength: DB.Space.s)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(DB.textSecondary).frame(width: 22).accessibilityHidden(true)
        }
        .padding(DB.Space.l).frame(minHeight: DB.minTarget).contentShape(Rectangle())
        .accessibilityElement(children: .combine).accessibilityHint("Opens the guide")
    }
}

struct StepA: View {
    let ctx: StepContext
    @ScaledMetric(relativeTo: .footnote) private var badge: CGFloat = 24

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: DB.Space.m) {
                    Text("\(ctx.chapterTitle.uppercased()) · \(ctx.counter)").font(.dbLabel).foregroundStyle(DB.accentLight)
                    Text(ctx.step.title).font(.dbDisplay(.title)).tracking(-1).foregroundStyle(.white).accessibilityAddTraits(.isHeader)
                    Pips(handled: ctx.handled, current: ctx.index, on: .white, off: .white.opacity(0.3)).padding(.top, DB.Space.xs)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, DB.Space.xl).padding(.top, DB.Space.s).padding(.bottom, DB.Space.xl + 28)
                .background(DB.accentFill.padding(.top, -1000))

                VStack(alignment: .leading, spacing: DB.Space.xl) {
                    Text(ctx.step.why)
                    if ctx.step.kind == .setting { destination }
                    else { Label(ctx.step.kind == .offDevice ? "Done outside Settings" : "Good to know", systemImage: "info.circle").font(.footnote.weight(.semibold)).foregroundStyle(DB.accentText) }
                    ExploreInstructions(items: ctx.step.instructions) { n in
                        Text("\(n)").font(.footnote.monospaced().bold()).frame(width: badge, height: badge).background(DB.accentFill, in: Circle()).foregroundStyle(.white)
                    }
                    if let t = ctx.step.tradeoff { TradeoffNote(text: t) }
                    if let n = ctx.note { Text(n).font(.footnote).foregroundStyle(DB.textSecondary) }
                }
                .padding(DB.Space.xl).frame(maxWidth: .infinity, alignment: .leading)
                .background(DB.paper, in: UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28))
                .padding(.top, -28)
            }
        }
        .background(DB.paper)
        .toolbarBackground(.hidden, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: DB.Space.s) {
                Button("Done") { ctx.record(.done) }.buttonStyle(DBButtonStyle())
                HStack(spacing: DB.Space.s) {
                    Button("Skip") { ctx.record(.skipped) }.buttonStyle(DBButtonStyle(kind: .secondary))
                    Button("Doesn't apply") { ctx.record(.notApplicable) }.buttonStyle(DBButtonStyle(kind: .secondary))
                }
            }
            .padding(.horizontal, DB.Space.xl).padding(.vertical, DB.Space.m).background(DB.paper)
        }
    }

    /// Where to go, destination first: the last stop is the biggest thing in the card. Text only, never a link.
    private var destination: some View {
        HStack(alignment: .top, spacing: DB.Space.m) {
            ZStack {
                ShieldShape().fill(DB.accentFill)
                KeyholeShape().fill(.white).frame(width: 9, height: 17).offset(y: -2)
            }
            .frame(width: 32, height: 40).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: DB.Space.xs) {
                Text(ctx.path.dropLast().joined(separator: "  ›  ")).font(.dbLabel).foregroundStyle(DB.textSecondary)
                Text(ctx.path.last ?? "").font(.title3.weight(.bold)).foregroundStyle(DB.accentText)
            }
        }
        .padding(DB.Space.l).frame(maxWidth: .infinity, alignment: .leading)
        .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ctx.path.first == "Settings" ? "In Settings: " + ctx.path.dropFirst().joined(separator: ", then ") : ctx.path.joined(separator: ", then "))
    }
}
#endif
