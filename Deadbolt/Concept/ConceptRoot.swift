import SwiftUI

// Concept 1 "Strike Plate": studio look. Warm paper, terracotta, heavy grotesk, mono labels.
private extension Color {
    static let paper = Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(red: 0.11, green: 0.105, blue: 0.095, alpha: 1) : UIColor(red: 0.98, green: 0.973, blue: 0.957, alpha: 1) })
    static let card = Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(red: 0.16, green: 0.15, blue: 0.135, alpha: 1) : UIColor(red: 1, green: 0.98, blue: 0.953, alpha: 1) })
    static let clay = Color(red: 0.77, green: 0.4, blue: 0.29)
    static let clayDeep = Color(red: 0.58, green: 0.27, blue: 0.18)
}

struct ConceptRoot: View {
    var body: some View {
        if Launch.screen == "step" { StepScreen() } else { PickerScreen() }
    }
}

private struct PickerScreen: View {
    @State private var selected: Level = .secure
    var body: some View {
        ZStack { Color.paper.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 20) {
                Text("STEP 01 / PICK A LEVEL").font(.caption.monospaced().weight(.semibold)).tracking(1).foregroundStyle(Color.clay)
                Text("How tight should it be?").font(.system(.largeTitle, design: .default).weight(.black)).tracking(-1.5).lineSpacing(-4)
                Text("iOS won't let apps see your settings, so DeadBolt doesn't pretend to. You flip the switches; we show you where.")
                    .font(.subheadline).foregroundStyle(.secondary)
                VStack(spacing: 12) {
                    ForEach(Level.allCases) { l in
                        Button { withAnimation(.spring(duration: 0.3, bounce: 0.3)) { selected = l } } label: {
                            HStack(spacing: 14) {
                                Image(systemName: selected == l ? "lock.fill" : "lock.open").font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(selected == l ? Color.clay : Color.clear, in: RoundedRectangle(cornerRadius: 12))
                                    .foregroundStyle(selected == l ? .white : Color.clay)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(l.name).font(.title3.weight(.heavy)).tracking(-0.5)
                                    Text(l.blurb).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.leading)
                                }
                                Spacer()
                                Text("~\(l.minutes) MIN").font(.caption2.monospaced())
                            }
                            .padding(14)
                            .background(Color.card, in: RoundedRectangle(cornerRadius: 20))
                            .overlay(RoundedRectangle(cornerRadius: 20).stroke(selected == l ? Color.clay : Color.primary.opacity(0.08), lineWidth: selected == l ? 2 : 1))
                            .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
                        }.buttonStyle(.plain).foregroundStyle(.primary)
                         .accessibilityAddTraits(selected == l ? .isSelected : [])
                    }
                }
                Spacer()
                Button { } label: { Text("Start \(selected.name)").font(.headline).frame(maxWidth: .infinity, minHeight: 52) }
                    .buttonStyle(.borderedProminent).tint(Color.clay).clipShape(RoundedRectangle(cornerRadius: 16))
            }.padding(20)
        }
    }
}

private struct StepScreen: View {
    let s = Mock.steps[0]
    var body: some View {
        ZStack { Color.paper.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 16) {
                HStack { Text("LOCK SCREEN · STEP 01 / 03").font(.caption.monospaced().weight(.semibold)).foregroundStyle(Color.clay); Spacer() }
                // Bolt: slides toward the strike plate as steps finish.
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.primary.opacity(0.08)).frame(height: 10)
                    Capsule().fill(LinearGradient(colors: [Color.clay, Color.clayDeep], startPoint: .top, endPoint: .bottom)).frame(width: 120, height: 10)
                }.accessibilityLabel("1 of 3 steps done")
                Text(s.title).font(.system(.title, design: .default).weight(.black)).tracking(-1)
                Text(s.why).font(.body).foregroundStyle(.secondary)
                HStack(spacing: 6) {
                    ForEach(Array(s.path.enumerated()), id: \.offset) { i, p in
                        if i > 0 { Image(systemName: "chevron.right").font(.caption2) }
                        Text(p).font(.caption.monospaced())
                    }
                }.padding(10).background(Color.card, in: RoundedRectangle(cornerRadius: 12))
                 .accessibilityLabel("Settings, then Face ID and Passcode, then Stolen Device Protection")
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(Array(s.instructions.enumerated()), id: \.offset) { i, t in
                        HStack(alignment: .top) { Text("\(i + 1)").font(.footnote.monospaced().bold()).frame(width: 22, height: 22).background(Color.clay, in: Circle()).foregroundStyle(.white); Text(t) }
                    }
                }
                if let t = s.tradeoff { Label(t, systemImage: "scalemass").font(.footnote).padding(12).frame(maxWidth: .infinity, alignment: .leading).background(Color.clay.opacity(0.12), in: RoundedRectangle(cornerRadius: 12)) }
                Spacer()
                Button { } label: { Text("Done").font(.headline).frame(maxWidth: .infinity, minHeight: 52) }.buttonStyle(.borderedProminent).tint(Color.clay)
                HStack { Button("Skip") {}.frame(maxWidth: .infinity, minHeight: 44); Button("Doesn't apply") {}.frame(maxWidth: .infinity, minHeight: 44) }.buttonStyle(.bordered).tint(.secondary)
            }.padding(20)
        }
    }
}
