import SwiftUI

/// Design tokens for the Strike Plate layout, blue palette. See DESIGN.md.
enum DB {
    enum Space { static let xs: CGFloat = 4, s: CGFloat = 8, m: CGFloat = 12, l: CGFloat = 16, xl: CGFloat = 24, xxl: CGFloat = 32 }
    enum Radius { static let chip: CGFloat = 12, card: CGFloat = 20, button: CGFloat = 16 }
    static let minTarget: CGFloat = 44

    /// Bright blue for icons and large moments.
    static let accent = Color(red: 0.235, green: 0.478, blue: 0.965)       // #3C7AF6
    /// Primary button fill: white text on it is 5.6:1.
    static let accentFill = Color(red: 0.039, green: 0.373, blue: 0.878)    // #0A5FE0
    static let accentDeep = Color(red: 0.027, green: 0.247, blue: 0.671)    // #073FAB
    static let accentLight = Color(red: 0.463, green: 0.655, blue: 1.0)    // #76A7FF

    /// Small accent text: #0A5FE0 on white (5.6:1), light blue on navy (>7:1).
    static let accentText = dynamic(light: UIColor(red: 0.039, green: 0.373, blue: 0.878, alpha: 1),
                                  dark: UIColor(red: 0.463, green: 0.655, blue: 1.0, alpha: 1))
    static let paper = dynamic(light: UIColor(red: 0.949, green: 0.965, blue: 0.988, alpha: 1),   // #F2F6FC
                               dark: UIColor(red: 0.043, green: 0.071, blue: 0.125, alpha: 1))    // #0B1220
    static let card = dynamic(light: UIColor.white,                                                  // #FFFFFF
                              dark: UIColor(red: 0.082, green: 0.125, blue: 0.212, alpha: 1))   // #152036

    /// Lockdown: dark card with a warning orange. Orange on this dark is 8:1; white on it is 15:1.
    static let lockdownTop = Color(red: 0.11, green: 0.06, blue: 0.05)      // #1C100D
    static let lockdownBottom = Color(red: 0.20, green: 0.08, blue: 0.06)   // #331410
    static let warning = Color(red: 1.0, green: 0.54, blue: 0.36)           // #FF8A5B
    static let warningFill = Color(red: 0.93, green: 0.25, blue: 0.12)      // #ED401F

    /// Secondary text. iOS's built-in secondary grey is 3.2:1 on our paper (fails AA); these are 6.7:1 or better.
    static let textSecondary = dynamic(light: UIColor(red: 0.302, green: 0.341, blue: 0.412, alpha: 1),   // #4D5769
                                       dark: UIColor(red: 0.663, green: 0.706, blue: 0.776, alpha: 1))    // #A9B4C6

    private static func dynamic(light: UIColor, dark: UIColor) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? dark : light })
    }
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
