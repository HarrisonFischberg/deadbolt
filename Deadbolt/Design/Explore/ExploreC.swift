#if DEBUG
import SwiftUI

// Direction C, "Bolt Line": the guided path. A real bolt sliding toward its strike plate, and the current
// chapter opened on Home as a line of stops with the next one ready to open. SF Rounded, pill actions.

private extension Font {
    static func round(_ style: Font.TextStyle, _ weight: Font.Weight = .bold) -> Font { .system(style, design: .rounded).weight(weight) }
}
private let cardRadius: CGFloat = 24   // C's shape rule: cards 24, actions and tags are pills

/// A bolt sliding toward the strike plate on the right; it reaches the plate only when everything is handled.
struct BoltBar: View {
    let fraction: Double
    var height: CGFloat = 22
    var body: some View {
        HStack(spacing: 0) {
            GeometryReader { g in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.1))
                    Capsule().fill(DB.accentFill).frame(width: max(height, g.size.width * fraction))
                        .overlay(alignment: .trailing) { Circle().fill(.white).padding(height * 0.22) }
                }
                .dbSpring(value: fraction)
            }
            .frame(height: height)
            // the strike plate: the box the bolt ends up in
            RoundedRectangle(cornerRadius: height * 0.22).strokeBorder(fraction >= 1 ? DB.accentFill : DB.textSecondary, lineWidth: max(1.5, height * 0.11))
                .frame(width: height * 0.7, height: height * 1.7).padding(.leading, 2)
        }
        .frame(height: height * 1.7)
        .accessibilityHidden(true)
    }
}

/// A stop on the line: handled, next, or still to do.
private struct Stop: View {
    enum Kind { case handled, next, todo }
    let kind: Kind
    var size: CGFloat = 26
    var body: some View {
        ZStack {
            switch kind {
            case .handled: Circle().fill(DB.accentFill); Image(systemName: "checkmark").font(.system(size: size * 0.45, weight: .heavy)).foregroundStyle(.white)
            case .next: Circle().fill(DB.card); Circle().strokeBorder(DB.accentFill, lineWidth: 4); Circle().fill(DB.accentFill).padding(size * 0.32)
            case .todo: Circle().fill(DB.card); Circle().strokeBorder(Color.primary.opacity(0.22), lineWidth: 2)
            }
        }
        .frame(width: size, height: size).accessibilityHidden(true)
    }
}

/// Rows hanging off one vertical line. Each row brings its stop; the line is drawn behind all of them.
private struct Line<Content: View>: View {
    var stopSize: CGFloat = 26
    @ViewBuilder let content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .background(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.12)).frame(width: 4).padding(.vertical, stopSize / 2).padding(.leading, stopSize / 2 - 2)
            }
    }
}

private struct PillStyle: ButtonStyle {
    var filled = true
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.round(.headline, .semibold))
            .frame(maxWidth: .infinity, minHeight: filled ? 54 : DB.minTarget)
            .foregroundStyle(filled ? Color.white : DB.accentText)
            .background(filled ? DB.accentFill : DB.accent.opacity(0.12), in: Capsule())
            .opacity(configuration.isPressed ? 0.85 : 1).scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}

struct HomeC: View {
    @Environment(ProgressStore.self) private var store
    let model: ExploreModel
    @Binding var path: NavigationPath
    @State private var query = ""

    private var matches: [Step] {
        model.steps.filter { $0.title.localizedCaseInsensitiveContains(query) || $0.why.localizedCaseInsensitiveContains(query) || $0.path(forMajor: Device.ios.major).joined(separator: " ").localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        ScrollView {
            if !query.isEmpty {
                LazyVStack(alignment: .leading, spacing: DB.Space.l) { SearchResults(matches: matches, query: query) }.padding(DB.Space.xl)
            } else {
                VStack(alignment: .leading, spacing: DB.Space.xl) {
                    VStack(alignment: .leading, spacing: DB.Space.s) {
                        HStack(alignment: .firstTextBaseline) {
                            Text("\(model.handled) of \(model.steps.count) steps handled").font(.round(.title3))
                            Spacer(minLength: DB.Space.s)
                            Text(model.level.name).font(.round(.footnote, .semibold)).foregroundStyle(DB.accentText)
                                .padding(.horizontal, DB.Space.m).padding(.vertical, DB.Space.xs).background(DB.accent.opacity(0.12), in: Capsule())
                                .accessibilityLabel("\(model.level.name) level")
                        }
                        BoltBar(fraction: Double(model.handled) / Double(max(model.steps.count, 1)))
                    }
                    if let ch = model.nextChapter, let next = model.next { upNext(ch, next) }
                    guides
                    VStack(alignment: .leading, spacing: DB.Space.m) {
                        Text("All chapters").font(.round(.title3)).accessibilityAddTraits(.isHeader)
                        VStack(spacing: 0) {
                            ForEach(Array(model.chapters.enumerated()), id: \.element.id) { i, ch in
                                if i > 0 { Divider().padding(.leading, DB.Space.l) }
                                NavigationLink(value: ch.chapter) { chapterRow(ch) }.buttonStyle(.plain)
                            }
                        }
                        .background(DB.card, in: RoundedRectangle(cornerRadius: cardRadius))
                    }
                }
                .padding(.horizontal, DB.Space.l + DB.Space.xs).padding(.vertical, DB.Space.m)
            }
        }
        .background(DB.paper)
        .navigationTitle("DeadBolt").navigationBarTitleDisplayMode(.large)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search steps")
    }

    /// The chapter you're in, opened: two stops back, the next stop with its button, two stops ahead.
    private func upNext(_ ch: ExploreModel.ChapterProgress, _ next: Step) -> some View {
        let at = ch.steps.firstIndex(of: next) ?? 0
        let window = Array(max(0, at - 2)...min(ch.steps.count - 1, at + 2))
        let after = ch.steps.count - 1 - (window.last ?? 0)
        return VStack(alignment: .leading, spacing: DB.Space.l) {
            HStack(alignment: .firstTextBaseline) {
                Text(ch.chapter.title).font(.round(.title3)).accessibilityAddTraits(.isHeader)
                Spacer(minLength: DB.Space.s)
                Text("\(ch.count) of \(ch.steps.count)").font(.round(.subheadline, .medium)).foregroundStyle(DB.textSecondary)
            }
            Line {
                ForEach(window, id: \.self) { i in
                    let s = ch.steps[i]
                    if s == next {
                        HStack(alignment: .top, spacing: DB.Space.m) {
                            Stop(kind: .next)
                            VStack(alignment: .leading, spacing: DB.Space.s) {
                                Text(s.title).font(.round(.headline)).multilineTextAlignment(.leading)
                                Text(s.path(forMajor: Device.ios.major).joined(separator: " › ")).font(.footnote).foregroundStyle(DB.textSecondary)
                                Button("Open this step") { path.append(StepRoute(steps: ch.steps, start: s)) }.buttonStyle(PillStyle()).padding(.top, DB.Space.xs)
                            }
                        }
                        .padding(.vertical, DB.Space.m)
                    } else {
                        NavigationLink(value: StepRoute(steps: ch.steps, start: s)) {
                            HStack(alignment: .center, spacing: DB.Space.m) {
                                Stop(kind: ch.handled[i] ? .handled : .todo)
                                Text(s.title).font(.round(.subheadline, .medium)).multilineTextAlignment(.leading)
                                    .foregroundStyle(ch.handled[i] ? DB.textSecondary : Color.primary)
                                Spacer(minLength: 0)
                            }
                            .frame(minHeight: DB.minTarget).contentShape(Rectangle())
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("\(s.title), \(ch.handled[i] ? (store.entry(s.id)?.status == .done ? "done" : "handled") : "not done")")
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            if after > 0 {
                NavigationLink(value: ch.chapter) {
                    Text("\(after) more in this chapter").font(.round(.subheadline, .semibold)).foregroundStyle(DB.accentText)
                        .frame(maxWidth: .infinity, minHeight: DB.minTarget, alignment: .leading).padding(.leading, 26 + DB.Space.m)
                }
            }
        }
        .padding(DB.Space.l + DB.Space.xs)
        .background(DB.card, in: RoundedRectangle(cornerRadius: cardRadius))
        .shadow(color: .black.opacity(0.06), radius: 12, y: 4)
    }

    private var guides: some View {
        VStack(alignment: .leading, spacing: DB.Space.m) {
            Text("Situation guides").font(.round(.title3)).accessibilityAddTraits(.isHeader)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: DB.Space.s) {
                    ForEach(ContentStore.shared.guides) { g in
                        NavigationLink(value: g) {
                            Label { Text(g.title).font(.round(.subheadline, .semibold)) } icon: { Image(systemName: g.symbol).foregroundStyle(DB.accent) }
                                .padding(.horizontal, DB.Space.l).frame(minHeight: DB.minTarget)
                                .background(DB.card, in: Capsule())
                        }
                        .buttonStyle(.plain).accessibilityHint("Opens the guide")
                    }
                }
            }
            .scrollClipDisabled()
        }
    }

    private func chapterRow(_ ch: ExploreModel.ChapterProgress) -> some View {
        HStack(spacing: DB.Space.l) {
            VStack(alignment: .leading, spacing: DB.Space.xs) {
                Text(ch.chapter.title).font(.round(.headline, .semibold))
                BoltBar(fraction: Double(ch.count) / Double(max(ch.steps.count, 1)), height: 8)
            }
            Text("\(ch.count) of \(ch.steps.count)").font(.round(.subheadline, .medium)).foregroundStyle(ch.complete ? DB.accentText : DB.textSecondary)
                .frame(minWidth: 64, alignment: .trailing)
        }
        .padding(.horizontal, DB.Space.l + DB.Space.xs).padding(.vertical, DB.Space.m).frame(minHeight: DB.minTarget).contentShape(Rectangle())
        .accessibilityElement(children: .combine).accessibilityLabel("\(ch.chapter.title), \(ch.count) of \(ch.steps.count) done")
    }
}

struct StepC: View {
    let ctx: StepContext
    @ScaledMetric(relativeTo: .footnote) private var badge: CGFloat = 26

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DB.Space.l + DB.Space.xs) {
                VStack(alignment: .leading, spacing: DB.Space.m) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(ctx.chapterTitle).font(.round(.subheadline, .semibold)).foregroundStyle(DB.accentText)
                        Spacer(minLength: DB.Space.s)
                        Text("Step \(ctx.index + 1) of \(ctx.steps.count)").font(.round(.subheadline, .medium)).foregroundStyle(DB.textSecondary)
                    }
                    BoltBar(fraction: Double(ctx.index + 1) / Double(max(ctx.steps.count, 1)), height: 12)
                    Text(ctx.step.title).font(.round(.title, .heavy)).accessibilityAddTraits(.isHeader)
                    Text(ctx.step.why).foregroundStyle(DB.textSecondary)
                }
                if ctx.step.kind == .setting { route }
                else { Label(ctx.step.kind == .offDevice ? "Done outside Settings" : "Good to know", systemImage: "info.circle").font(.round(.footnote, .semibold)).foregroundStyle(DB.accentText) }
                ExploreInstructions(items: ctx.step.instructions) { n in
                    Text("\(n)").font(.round(.footnote)).frame(width: badge, height: badge).background(DB.accent.opacity(0.14), in: Circle()).foregroundStyle(DB.accentText)
                }
                if let t = ctx.step.tradeoff {
                    Label(t, systemImage: "scalemass").font(.footnote)
                        .padding(DB.Space.l).frame(maxWidth: .infinity, alignment: .leading)
                        .background(DB.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: cardRadius))
                        .accessibilityLabel("Trade-off: \(t)")
                }
                if let n = ctx.note { Text(n).font(.footnote).foregroundStyle(DB.textSecondary) }
            }
            .padding(.horizontal, DB.Space.l + DB.Space.xs).padding(.vertical, DB.Space.m)
        }
        .background(DB.paper)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: DB.Space.s) {
                Button { ctx.record(.done) } label: { Label("Done", systemImage: "checkmark") }.buttonStyle(PillStyle())
                HStack(spacing: DB.Space.s) {
                    Button("Skip") { ctx.record(.skipped) }.buttonStyle(PillStyle(filled: false))
                    Button("Doesn't apply") { ctx.record(.notApplicable) }.buttonStyle(PillStyle(filled: false))
                }
            }
            .padding(.horizontal, DB.Space.l + DB.Space.xs).padding(.vertical, DB.Space.m).background(DB.paper)
        }
    }

    /// The Settings path as stops on the same line Home uses; the last stop is where you end up. Never a link.
    private var route: some View {
        VStack(alignment: .leading, spacing: DB.Space.s) {
            Text("Where to find it").font(.round(.footnote, .semibold)).foregroundStyle(DB.textSecondary)
            Line(stopSize: 22) {
                ForEach(Array(ctx.path.enumerated()), id: \.offset) { i, p in
                    let last = i == ctx.path.count - 1
                    HStack(spacing: DB.Space.m) {
                        Stop(kind: last ? .next : .todo, size: 22)
                        Text(p).font(last ? .round(.title3) : .round(.body, .medium)).foregroundStyle(last ? DB.accentText : Color.primary)
                    }
                    .frame(minHeight: 36)
                }
            }
        }
        .padding(DB.Space.l).frame(maxWidth: .infinity, alignment: .leading)
        .background(DB.card, in: RoundedRectangle(cornerRadius: cardRadius))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ctx.path.first == "Settings" ? "In Settings: " + ctx.path.dropFirst().joined(separator: ", then ") : ctx.path.joined(separator: ", then "))
    }
}
#endif
