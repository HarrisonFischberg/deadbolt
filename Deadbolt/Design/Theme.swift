import SwiftUI
import UIKit

/// The colour theme the user picked in Settings. Vault Indigo is the default; Classic Blue is the original look.
enum ThemeChoice: String, CaseIterable, Identifiable {
    case vaultIndigo, classicBlue

    static let storageKey = "theme"
    static let `default`: ThemeChoice = .vaultIndigo

    var id: String { rawValue }
    var name: String {
        switch self { case .vaultIndigo: "Vault Indigo"; case .classicBlue: "Classic Blue" }
    }
    var palette: Palette {
        switch self { case .vaultIndigo: .vaultIndigo; case .classicBlue: .classicBlue }
    }

    /// The saved choice, or the default when nothing (or something unknown) is saved.
    static func current(in defaults: UserDefaults = .standard) -> ThemeChoice {
        defaults.string(forKey: storageKey).flatMap(ThemeChoice.init(rawValue:)) ?? .default
    }
}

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

/// One theme's colour tokens. Every token has a light and a dark value. See DESIGN.md.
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
    /// Main, accent and supporting colours, shown as chips in Settings.
    let swatches: [Color]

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
        attention: dynamic(light: 0xA8352E, dark: 0xD9584E),
        swatches: [Color(hex: 0x2E4BA8), Color(hex: 0xA8352E), Color(hex: 0x535E83)])

    /// The original iPhone-like blue.
    static let classicBlue = Palette(
        accent: Color(hex: 0x3C7AF6),
        accentFill: Color(hex: 0x0A5FE0),        // white on it 5.6:1
        accentDeep: Color(hex: 0x073FAB),
        accentLight: Color(hex: 0x76A7FF),
        accentText: dynamic(light: 0x0A5FE0, dark: 0x76A7FF),
        paper: dynamic(light: 0xF2F6FC, dark: 0x0B1220),
        card: dynamic(light: 0xFFFFFF, dark: 0x152036),
        textSecondary: dynamic(light: 0x4D5769, dark: 0xA9B4C6),
        attention: Color(hex: 0x0A5FE0),
        swatches: [Color(hex: 0x0A5FE0), Color(hex: 0x76A7FF), Color(hex: 0x4D5769)])

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        let l = UIColor(hex: light), d = UIColor(hex: dark)
        return Color(UIColor { $0.userInterfaceStyle == .dark ? d : l })
    }
}

/// Design tokens. Colours come from the theme picked in Settings; RootView rebuilds the screen when it changes.
enum DB {
    enum Space { static let xs: CGFloat = 4, s: CGFloat = 8, m: CGFloat = 12, l: CGFloat = 16, xl: CGFloat = 24, xxl: CGFloat = 32 }
    enum Radius { static let chip: CGFloat = 12, card: CGFloat = 20, button: CGFloat = 16 }
    static let minTarget: CGFloat = 44

    static var palette: Palette { ThemeChoice.current().palette }

    static var accent: Color { palette.accent }
    static var accentFill: Color { palette.accentFill }
    static var accentDeep: Color { palette.accentDeep }
    static var accentLight: Color { palette.accentLight }
    static var accentText: Color { palette.accentText }
    static var paper: Color { palette.paper }
    static var card: Color { palette.card }
    static var textSecondary: Color { palette.textSecondary }
    static var attention: Color { palette.attention }

    /// Lockdown: dark card with a warning orange, the same in every theme. Orange on this dark is 8:1; white on it is 15:1.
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
}

extension View {
    /// Springy for physical moves; instant when Reduce Motion is on.
    func dbSpring<V: Equatable>(value: V) -> some View { modifier(DBSpring(value: value)) }
}

private struct DBSpring<V: Equatable>: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduce
    let value: V
    func body(content: Content) -> some View { content.animation(reduce ? nil : .spring(duration: 0.3, bounce: 0.3), value: value) }
}
