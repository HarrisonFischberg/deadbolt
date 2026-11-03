import SwiftUI

enum Level: Int, CaseIterable, Identifiable {
    case everyday = 1, secure, lockdown
    var id: Int { rawValue }
    var name: String { ["Everyday", "Secure", "Lockdown"][rawValue - 1] }
    var blurb: String {
        ["The settings everyone should have.",
         "Adds tracking, network and account hardening.",
         "Everything for people at higher risk."][rawValue - 1]
    }
    var minutes: Int { [15, 30, 45][rawValue - 1] }
}

struct Step: Identifiable {
    let id: String
    let chapter: String
    let title: String
    let why: String
    let path: [String]
    let instructions: [String]
    let tradeoff: String?
    let level: Level
    let minIOS: String
}

enum Mock {
    static let steps: [Step] = [
        Step(id: "stolen-device-protection", chapter: "Lock screen",
             title: "Turn on Stolen Device Protection",
             why: "Someone who watched you type your passcode still can't change your Apple Account or see your passwords without Face ID.",
             path: ["Settings", "Face ID & Passcode", "Stolen Device Protection"],
             instructions: ["Scroll down and tap Stolen Device Protection.", "Turn it on."],
             tradeoff: "Away from familiar places, some changes wait an hour.",
             level: .everyday, minIOS: "17.3"),
        Step(id: "auto-lock", chapter: "Lock screen", title: "Auto-lock after 30 seconds",
             why: "A phone that locks quickly gives a thief less time.",
             path: ["Settings", "Display & Brightness", "Auto-Lock"],
             instructions: ["Tap Auto-Lock.", "Choose 30 Seconds."],
             tradeoff: nil, level: .everyday, minIOS: "17.0"),
        Step(id: "locked-accessories", chapter: "Lock screen", title: "Block USB accessories while locked",
             why: "Stops forensic tools from talking to a locked phone over the port.",
             path: ["Settings", "Face ID & Passcode", "Allow Access When Locked", "Accessories"],
             instructions: ["Scroll to Allow Access When Locked.", "Turn Accessories off."],
             tradeoff: "Some chargers and car systems need the phone unlocked first.",
             level: .secure, minIOS: "17.0"),
    ]
}
