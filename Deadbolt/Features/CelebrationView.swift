import SwiftUI

/// "Great work!" pop-up shown when a chapter is finished. Respects Reduce Motion.
struct CelebrationView: View {
    let chapter: Chapter
    let finishedEverything: Bool
    let onDone: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    private let sparkColors: [Color] = [DB.accent, DB.accentLight, DB.accentDeep, DB.accent]

    private var message: String {
        finishedEverything ? "You've handled every step for this level." : "You've finished “\(chapter.title)”."
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea().accessibilityHidden(true)
            VStack(spacing: DB.Space.l) {
                ZStack {
                    ForEach(0..<3) { i in   // expanding rings
                        Circle().stroke(DB.accent.opacity(0.4), lineWidth: 3)
                            .frame(width: 90, height: 90)
                            .scaleEffect(appeared ? 1.7 + CGFloat(i) * 0.5 : 0.7)
                            .opacity(appeared ? 0 : 1)
                            .animation(reduceMotion ? nil : .easeOut(duration: 1.0).delay(Double(i) * 0.15), value: appeared)
                    }
                    ForEach(0..<10) { i in   // sparks
                        let angle = Double(i) / 10 * 2 * .pi
                        Circle().fill(sparkColors[i % sparkColors.count]).frame(width: 9, height: 9)
                            .offset(x: appeared ? cos(angle) * 85 : 0, y: appeared ? sin(angle) * 85 : 0)
                            .scaleEffect(appeared ? 0.3 : 1).opacity(appeared ? 0 : 1)
                            .animation(reduceMotion ? nil : .easeOut(duration: 0.9).delay(0.1), value: appeared)
                    }
                    Image(systemName: "checkmark.shield.fill").font(.system(size: 76)).foregroundStyle(DB.accent)
                        .scaleEffect(appeared ? 1 : 0.2)
                        .animation(reduceMotion ? nil : .spring(duration: 0.55, bounce: 0.5), value: appeared)
                        .symbolEffect(.bounce, options: reduceMotion ? .nonRepeating.speed(0.001) : .nonRepeating, value: appeared)
                }.frame(height: 150).accessibilityHidden(true)
                Text("Great work!").font(.dbDisplay(.title)).tracking(-1).accessibilityAddTraits(.isHeader)
                Text(message).font(.body).foregroundStyle(DB.textSecondary).multilineTextAlignment(.center)
                Button("Continue", action: onDone).buttonStyle(DBButtonStyle())
            }
            .padding(DB.Space.xl)
            .background(DB.card, in: RoundedRectangle(cornerRadius: DB.Radius.card))
            .shadow(color: .black.opacity(0.2), radius: 24, y: 8)
            .padding(DB.Space.xl)
            .scaleEffect(appeared || reduceMotion ? 1 : 0.9)
            .animation(reduceMotion ? nil : .spring(duration: 0.4, bounce: 0.3), value: appeared)
        }
        .accessibilityElement(children: .contain).accessibilityAddTraits(.isModal)
        .sensoryFeedback(.success, trigger: appeared)
        .onAppear {
            appeared = true
            AccessibilityNotification.Announcement("Great work! \(message)").post()
        }
    }
}
