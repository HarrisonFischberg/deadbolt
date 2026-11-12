import SwiftUI
import UIKit

/// Light, dark, or follow the iPhone. Always starts on Match System.
enum Appearance: String, CaseIterable, Identifiable {
    case system, light, dark

    static let storageKey = "appearance"
    static let `default`: Appearance = .system

    var id: String { rawValue }
    var name: String {
        switch self { case .system: "Match System"; case .light: "Light"; case .dark: "Dark" }
    }
    var interfaceStyle: UIUserInterfaceStyle {
        switch self { case .system: .unspecified; case .light: .light; case .dark: .dark }
    }

    static func current(in defaults: UserDefaults = .standard) -> Appearance {
        defaults.string(forKey: storageKey).flatMap(Appearance.init(rawValue:)) ?? .default
    }

    /// Applies the choice to every window, so sheets and system controls follow it too.
    @MainActor func apply() {
        for case let scene as UIWindowScene in UIApplication.shared.connectedScenes {
            for window in scene.windows { window.overrideUserInterfaceStyle = interfaceStyle }
        }
    }
}

/// Vault Indigo colour tokens. Every token has a light and a dark value. See DESIGN.md.
struct Palette {
    /// Icons and large moments.
    let accent: Color
    /// Primary button fill and selected states. White text on it passes 4.5:1.
    let accentFill: Color
    let accentDeep: Color
    let accentLight: Color
    /// Small accent text: passes 4.5:1 on paper and card in both modes.
    let accentText: Color
    let paper: Color
    let card: Color
    let textSecondary: Color
    /// Needs-attention outlines (iOS changed, cautions).
    let attention: Color

    /// Main #2E4BA8, accent #A8352E (hue +137.5°), supporting #535E83 (main at 40% saturation).
    static let vaultIndigo = Palette(
        accent: dynamic(light: 0x2E4BA8, dark: 0x8EA2E6),
        accentFill: Color(hex: 0x2E4BA8),        // white on it 7.8:1
        accentDeep: Color(hex: 0x1F3478),
        accentLight: Color(hex: 0xB9C6F2),
        accentText: dynamic(light: 0x2E4BA8, dark: 0xB9C6F2),
        paper: dynamic(light: 0xF3F4FA, dark: 0x12162B),
        card: dynamic(light: 0xFFFFFF, dark: 0x1D2342),
        textSecondary: dynamic(light: 0x535E83, dark: 0xB9C1DA),   // 5.9:1 on light paper, 9:1 on dark paper
        attention: dynamic(light: 0xA8352E, dark: 0xD9584E))

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        let l = UIColor(hex: light), d = UIColor(hex: dark)
        return Color(UIColor { $0.userInterfaceStyle == .dark ? d : l })
    }
}

/// Design tokens. Vault Indigo is the only theme; light and dark follow the Appearance setting.
enum DB {
    enum Space { static let xs: CGFloat = 4, s: CGFloat = 8, m: CGFloat = 12, l: CGFloat = 16, xl: CGFloat = 24, xxl: CGFloat = 32 }
    /// tile: icon tiles inside rows. chip: notes and small tiles. button, card. sheet: the paper sheet under a header.
    enum Radius { static let tile: CGFloat = 8, chip: CGFloat = 12, card: CGFloat = 20, button: CGFloat = 16, sheet: CGFloat = 28 }
    /// move: things that travel or fill (springy). select: selection and fades. press: touch-down on cards and rows.
    /// All are skipped under Reduce Motion (the state still changes, instantly).
    enum Motion {
        static let move = Animation.spring(duration: 0.3, bounce: 0.3)
        static let fill = Animation.spring(duration: 0.7, bounce: 0.2)
        static let select = Animation.easeOut(duration: 0.18)
        static let press = Animation.easeOut(duration: 0.1)
        /// How far a pressed button or card dips.
        static let pressScale: CGFloat = 0.97
    }
    /// The only haptics the app plays. Named by what happened, not by how it feels.
    enum Haptic {
        /// A step marked done, or a chapter finished.
        static let done = SensoryFeedback.success
        /// A different level picked on the level screen.
        static let pick = SensoryFeedback.selection
        /// Everything deleted (Undo is on screen).
        static let deleted = SensoryFeedback.warning
    }
    static let minTarget: CGFloat = 44

    static let palette: Palette = .vaultIndigo

    static var accent: Color { palette.accent }
    static var accentFill: Color { palette.accentFill }
    static var accentDeep: Color { palette.accentDeep }
    static var accentLight: Color { palette.accentLight }
    static var accentText: Color { palette.accentText }
    static var paper: Color { palette.paper }
    static var card: Color { palette.card }
    static var textSecondary: Color { palette.textSecondary }
    static var attention: Color { palette.attention }

    /// The indigo header at the top of every main screen. Same fill in light and dark.
    static var header: Color { palette.accentFill }
    /// Titles and counts on the header: 7.8:1.
    static let onHeader = Color.white
    /// Mono labels and supporting lines on the header: 4.6:1.
    static var onHeaderMuted: Color { palette.accentLight }
    /// Unfilled pips, rails and hairlines on paper and card.
    static let track = Color.primary.opacity(0.14)

    /// Lockdown: dark card with a warning orange, Orange on this dark is 8:1; white on it is 15:1.
    static let lockdownTop = Color(red: 0.11, green: 0.06, blue: 0.05)      // #1C100D
    static let lockdownBottom = Color(red: 0.20, green: 0.08, blue: 0.06)   // #331410
    static let warning = Color(red: 1.0, green: 0.54, blue: 0.36)           // #FF8A5B
    static let warningFill = Color(red: 0.93, green: 0.25, blue: 0.12)      // #ED401F
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

extension Color {
    init(hex: UInt32) { self.init(uiColor: UIColor(hex: hex)) }
}

extension Font {
    /// Heavy, tight grotesk for display moments. Scales with Dynamic Type.
    static func dbDisplay(_ style: Font.TextStyle = .largeTitle) -> Font { .system(style).weight(.black) }
    /// Mono uppercase label (step counters, breadcrumbs).
    static var dbLabel: Font { .caption.monospaced().weight(.semibold) }
    /// Section headings on the paper sheet ("Chapters").
    static var dbSection: Font { .dbDisplay(.title2) }
}

extension View {
    /// Springy for physical moves; instant when Reduce Motion is on.
    func dbSpring<V: Equatable>(value: V) -> some View { dbAnimation(DB.Motion.move, value: value) }
    /// Any motion token; instant when Reduce Motion is on.
    func dbAnimation<V: Equatable>(_ animation: Animation, value: V) -> some View { modifier(DBAnimation(animation: animation, value: value)) }

    /// The indigo header block at the top of a scrolling page. `bottom` is the space under its content;
    /// add `DB.Radius.sheet` when a `dbSheet()` follows, because the sheet slides up over that much.
    func dbHeader(bottom: CGFloat = DB.Space.xl + DB.Radius.sheet) -> some View {
        frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, DB.Space.xl).padding(.top, DB.Space.s).padding(.bottom, bottom)
            .background(DB.header.padding(.top, -1000))   // also covers pull-down overscroll
    }

    /// The paper sheet that carries a page's content under a `dbHeader()`.
    func dbSheet() -> some View {
        padding(DB.Space.xl).frame(maxWidth: .infinity, alignment: .leading)
            .background(DB.paper, in: UnevenRoundedRectangle(topLeadingRadius: DB.Radius.sheet, topTrailingRadius: DB.Radius.sheet))
            .padding(.top, -DB.Radius.sheet)
    }

    /// Navigation bar that continues the header: solid indigo with light text, at every scroll position.
    func dbHeaderBar() -> some View {
        toolbarBackground(DB.header, for: .navigationBar).toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }

    /// The one raised surface per screen (the Next card, pop-ups). Everything else is flat card on paper.
    func dbRaised() -> some View { shadow(color: .black.opacity(0.12), radius: 16, y: 6) }
}

private struct DBAnimation<V: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduce
    let animation: Animation
    let value: V
    func body(content: Content) -> some View { content.animation(reduce ? nil : animation, value: value) }
}

/// `withAnimation` with a motion token; instant when Reduce Motion is on.
@MainActor func dbAnimate(_ animation: Animation = DB.Motion.select, _ body: () -> Void) {
    withAnimation(UIAccessibility.isReduceMotionEnabled ? nil : animation, body)
}
