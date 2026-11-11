import SwiftUI

/// Buttons: default, pressed, disabled, in-progress. Min 44pt tall.
struct DBButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary }
    var kind: Kind = .primary
    var isLoading = false
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: DB.Space.s) {
            if isLoading { ProgressView().tint(kind == .primary ? .white : DB.accentText) }
            configuration.label.multilineTextAlignment(.center)
        }
        .font(.headline)
        .frame(maxWidth: .infinity, minHeight: kind == .primary ? 52 : DB.minTarget)
        .foregroundStyle(kind == .primary ? Color.white : DB.accentText)
        .background(kind == .primary ? DB.accentFill : DB.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: DB.Radius.button))
        .opacity(enabled ? (configuration.isPressed ? 0.85 : 1) : 0.4)
        .scaleEffect(configuration.isPressed ? 0.98 : 1)
        .dbSpring(value: configuration.isPressed)
        .allowsHitTesting(!isLoading)
    }
}

/// Level choice card. Each level has its own look: Everyday is light and casual, Secure is bold blue,
/// Lockdown is a dark warning card because it is the most restrictive.
struct LevelCard: View {
    let level: Level
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var onColour: Bool { level != .everyday }
    private var text: Color { onColour ? .white : .primary }
    private var secondary: Color { onColour ? .white.opacity(0.92) : DB.textSecondary }

    private var background: AnyShapeStyle {
        switch level {
        case .everyday: AnyShapeStyle(DB.card)
        case .secure: AnyShapeStyle(LinearGradient(colors: [DB.accentFill, DB.accentDeep], startPoint: .topLeading, endPoint: .bottomTrailing))
        case .lockdown: AnyShapeStyle(LinearGradient(colors: [DB.lockdownTop, DB.lockdownBottom], startPoint: .topLeading, endPoint: .bottomTrailing))
        }
    }
    private var ring: Color {
        switch level { case .everyday: DB.accentFill; case .secure: .white; case .lockdown: DB.warning }
    }
    private var iconBackground: Color {
        switch level { case .everyday: DB.accent.opacity(0.14); case .secure: .white.opacity(0.2); case .lockdown: DB.warningFill }
    }
    private var iconColour: Color { level == .everyday ? DB.accentText : .white }
    private var badgeColour: Color { level == .lockdown ? DB.warning : (level == .secure ? .white.opacity(0.92) : DB.accentText) }

    var body: some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: DB.Space.l) {
                Image(systemName: level.symbol).font(.system(size: level == .everyday ? 22 : 26, weight: level == .everyday ? .regular : .bold))
                    .frame(width: 48, height: 48)
                    .background(iconBackground, in: RoundedRectangle(cornerRadius: DB.Radius.chip))
                    .foregroundStyle(iconColour)
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.badge).font(.caption2.monospaced().weight(.bold)).tracking(1).foregroundStyle(badgeColour)
                    Text(level.name).font(level == .everyday ? .title3.weight(.semibold) : .title2.weight(.black)).foregroundStyle(text)
                    Text(level.blurb).font(.footnote).foregroundStyle(secondary).multilineTextAlignment(.leading).lineLimit(2)
                }
                Spacer(minLength: DB.Space.s)
                VStack(alignment: .trailing, spacing: DB.Space.s) {
                    ZStack {   // two stacked symbols cross-fade; swapping one symbol while a spring runs made it flicker
                        Image(systemName: "circle").foregroundStyle(onColour ? .white.opacity(0.6) : Color.primary.opacity(0.3))
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(ring).opacity(isSelected ? 1 : 0)
                    }.font(.title3)
                    Text("~\(level.minutes) MIN").font(.caption2.monospaced()).foregroundStyle(secondary)
                }
            }
            .padding(DB.Space.m)
            .background(background, in: RoundedRectangle(cornerRadius: DB.Radius.card))
            .overlay(RoundedRectangle(cornerRadius: DB.Radius.card)
                .stroke(isSelected ? ring : (level == .lockdown ? DB.warning.opacity(0.5) : (onColour ? Color.white.opacity(0.25) : Color.primary.opacity(0.1))),
                        lineWidth: isSelected ? 3 : 1))
            .shadow(color: (level == .lockdown ? DB.warningFill : level == .secure ? DB.accentFill : .black).opacity(isSelected ? 0.35 : 0.08), radius: isSelected ? 14 : 8, y: 4)
        }
        .buttonStyle(.plain)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: isSelected)   // no bounce: overshoot made opacity and shadow flicker
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityLabel("\(level.name), \(level.badge.lowercased()). \(level.blurb) About \(level.minutes) minutes.")
    }
}

/// Settings path shown as text; never a link (no public deep links exist).
struct Breadcrumb: View {
    let path: [String]
    var body: some View {
        VStack(alignment: .leading, spacing: DB.Space.xs) {
            ForEach(Array(path.enumerated()), id: \.offset) { i, p in
                HStack(spacing: DB.Space.xs) {
                    if i > 0 { Image(systemName: "arrow.turn.down.right").font(.caption2).foregroundStyle(DB.textSecondary) }
                    Text(p).font(.dbLabel).foregroundStyle(i == path.count - 1 ? DB.accentText : Color.primary)
                }.padding(.leading, CGFloat(i) * DB.Space.s)
            }
        }
        .padding(DB.Space.m).frame(maxWidth: .infinity, alignment: .leading)
        .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.chip))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(path.first == "Settings" ? "In Settings: " + path.dropFirst().joined(separator: ", then ") : path.joined(separator: ", then "))
    }
}

struct TradeoffNote: View {
    let text: String
    var body: some View {
        Label(text, systemImage: "scalemass").font(.footnote)
            .padding(DB.Space.m).frame(maxWidth: .infinity, alignment: .leading)
            .background(DB.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: DB.Radius.chip))
            .accessibilityLabel("Trade-off: \(text)")
    }
}

/// The bolt: a bar that slides toward the strike plate as steps are done.
struct BoltProgress: View {
    let done: Int, total: Int
    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.primary.opacity(0.1))
                Capsule().fill(LinearGradient(colors: [DB.accent, DB.accentDeep], startPoint: .top, endPoint: .bottom))
                    .frame(width: max(14, g.size.width * CGFloat(done) / CGFloat(max(total, 1))))
            }.dbSpring(value: done)
        }
        .frame(height: 10)
        .accessibilityElement(children: .ignore).accessibilityLabel("\(done) of \(total) steps done")
    }
}
