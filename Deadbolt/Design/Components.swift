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

/// Level choice card: unselected, selected.
struct LevelCard: View {
    let level: Level
    let isSelected: Bool
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: DB.Space.l) {
                Image(systemName: isSelected ? "lock.fill" : "lock.open").font(.title2)
                    .frame(width: DB.minTarget, height: DB.minTarget)
                    .background(isSelected ? DB.accentFill : .clear, in: RoundedRectangle(cornerRadius: DB.Radius.chip))
                    .foregroundStyle(isSelected ? Color.white : DB.accentText)
                VStack(alignment: .leading, spacing: 2) {
                    Text(level.name).font(.title3.weight(.heavy))
                    Text(level.blurb).font(.footnote).foregroundStyle(DB.textSecondary).multilineTextAlignment(.leading)
                }
                Spacer(minLength: DB.Space.s)
                Text("~\(level.minutes) MIN").font(.caption2.monospaced()).foregroundStyle(DB.textSecondary)
            }
            .padding(DB.Space.l)
            .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
            .overlay(RoundedRectangle(cornerRadius: DB.Radius.card).stroke(isSelected ? DB.accentFill : Color.primary.opacity(0.1), lineWidth: isSelected ? 2 : 1))
            .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
        }
        .buttonStyle(.plain).foregroundStyle(.primary)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint("Selects the \(level.name) level, about \(level.minutes) minutes")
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
        .accessibilityLabel("In Settings: " + path.dropFirst().joined(separator: ", then "))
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
