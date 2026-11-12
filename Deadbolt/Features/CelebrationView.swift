import SwiftUI

/// "Great work!" pop-up shown when a chapter is finished. Respects Reduce Motion.
struct CelebrationView: View {
    let chapter: Chapter
    let finishedEverything: Bool
    /// Steps handled at this level, for the shield and the line under it.
    let handled: Int, total: Int
    let onDone: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    private let sparkColors: [Color] = [DB.onHeader, DB.onHeaderMuted, DB.onHeader, DB.onHeaderMuted]

    private var message: String {
        finishedEverything ? "You've handled every step for this level." : "You've finished “\(chapter.title)”."
    }

    var body: some View {
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea().accessibilityHidden(true)
            VStack(spacing: 0) {
                ZStack {
                    ForEach(0..<3) { i in   // expanding rings
                        Circle().stroke(DB.onHeader.opacity(0.4), lineWidth: 3)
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
                    // the Home shield, filling up to the new count
                    ShieldGauge(fraction: appeared || reduceMotion ? Double(handled) / Double(max(total, 1)) : 0, width: 92)
                }
                .frame(maxWidth: .infinity).frame(height: 190)
                .background(DB.header).accessibilityHidden(true)
                VStack(spacing: DB.Space.l) {
                    Text("Great work!").font(.dbDisplay(.title)).tracking(-1).accessibilityAddTraits(.isHeader)
                    VStack(spacing: DB.Space.xs) {
                        Text(message).font(.body).multilineTextAlignment(.center)
                        Text("\(handled) of \(total) steps handled").font(.dbLabel).foregroundStyle(DB.textSecondary)
                    }
                    Button("Continue", action: onDone).buttonStyle(DBButtonStyle())
                }
                .padding(DB.Space.xl)
            }
            .background(DB.card)
            .clipShape(RoundedRectangle(cornerRadius: DB.Radius.card))
            .dbRaised()
            .padding(DB.Space.xl)
            .scaleEffect(appeared || reduceMotion ? 1 : 0.9)
            .animation(reduceMotion ? nil : .spring(duration: 0.4, bounce: 0.3), value: appeared)
        }
        .accessibilityElement(children: .contain).accessibilityAddTraits(.isModal)
        .sensoryFeedback(DB.Haptic.done, trigger: appeared)
        .onAppear {
            appeared = true
            AccessibilityNotification.Announcement("Great work! \(message)").post()
        }
    }
}
