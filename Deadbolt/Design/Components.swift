import SwiftUI

/// Buttons: default, pressed, disabled. Min 44pt tall.
struct DBButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary }
    var kind: Kind = .primary
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label.multilineTextAlignment(.center)
        .font(.headline)
        .frame(maxWidth: .infinity, minHeight: kind == .primary ? 52 : DB.minTarget)
        .foregroundStyle(kind == .primary ? Color.white : DB.accentText)
        .background(kind == .primary ? DB.accentFill : DB.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: DB.Radius.button))
        .opacity(enabled ? (configuration.isPressed ? 0.85 : 1) : 0.4)
        .scaleEffect(configuration.isPressed ? DB.Motion.pressScale : 1)
        .dbSpring(value: configuration.isPressed)
    }
}

/// Pressed state for things you tap to open or pick: cards dip, rows inside a grouped card tint like a system row.
struct DBPressStyle: ButtonStyle {
    var row = false
    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        configuration.label
            .background(Color.primary.opacity(row && pressed ? 0.08 : 0))
            .opacity(!row && pressed ? 0.8 : 1)
            .scaleEffect(!row && pressed ? DB.Motion.pressScale : 1)
            .dbAnimation(DB.Motion.press, value: pressed)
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
        .buttonStyle(DBPressStyle())
        .animation(reduceMotion ? nil : DB.Motion.select, value: isSelected)   // no bounce: overshoot made opacity and shadow flicker
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityLabel("\(level.name), \(level.badge.lowercased()). \(level.blurb) About \(level.minutes) minutes.")
    }
}

/// Settings path shown as text; never a link (no public deep links exist).
struct Breadcrumb: View {
    let path: [String]
    var body: some View {
        HStack(alignment: .top, spacing: DB.Space.m) {   // destination first: the last stop is the biggest text
            ShieldMark()
            VStack(alignment: .leading, spacing: DB.Space.xs) {
                if path.count > 1 { Text(path.dropLast().joined(separator: "  ›  ")).font(.dbLabel).foregroundStyle(DB.textSecondary) }
                Text(path.last ?? "").font(.title3.weight(.bold)).foregroundStyle(DB.accentText)
            }
        }
        .padding(DB.Space.l).frame(maxWidth: .infinity, alignment: .leading)
        .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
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

/// The shield with its keyhole, as a flat mark: indigo on paper and card, or white on the header.
struct ShieldMark: View {
    var width: CGFloat = 32
    var onHeader = false
    var body: some View {
        ZStack {
            ShieldShape().fill(onHeader ? DB.onHeader : DB.accent)   // accent is the lighter indigo in dark mode: 6.2:1 on card
            KeyholeShape().fill(onHeader ? DB.header : DB.card).frame(width: width * 0.29, height: width * 0.56).offset(y: -width * 0.07)
        }
        .frame(width: width, height: width * 1.24).accessibilityHidden(true)
    }
}

/// The shield on the header, filling from the bottom as steps are handled. It counts steps marked by the
/// user and nothing else, so it always sits beside the words "steps handled" and is hidden from VoiceOver.
struct ShieldGauge: View {
    let fraction: Double
    var width: CGFloat = 124
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        let h = width * 1.24
        ZStack {
            ShieldShape().fill(.white.opacity(0.22))
            ShieldShape().fill(DB.onHeader).mask(alignment: .bottom) { Rectangle().frame(height: h * fraction) }
            KeyholeShape().fill(DB.header).frame(width: width * 0.29, height: width * 0.56).offset(y: -h * 0.06)
            ShieldShape().stroke(DB.onHeader, lineWidth: max(1.5, width * 0.02))
        }
        .frame(width: width, height: h)
        .animation(reduceMotion ? nil : DB.Motion.fill, value: fraction)
        .accessibilityHidden(true)
    }
}

/// One pip per step: filled when the step has been handled, taller for the step on screen.
/// Always shown next to a written count, so it is hidden from VoiceOver.
struct Pips: View {
    let handled: [Bool]
    var current: Int? = nil
    var onHeader = false
    var body: some View {
        HStack(spacing: 3) {
            ForEach(Array(handled.enumerated()), id: \.offset) { i, h in
                Capsule().fill(h || i == current ? (onHeader ? DB.onHeader : DB.accent) : (onHeader ? Color.white.opacity(0.3) : DB.track))
                    .frame(maxWidth: 18).frame(height: i == current ? 10 : 5)
            }
        }
        .frame(height: 10)
        .dbSpring(value: handled).dbSpring(value: current)
        .accessibilityHidden(true)
    }
}
