import SwiftUI

enum Level: Int, CaseIterable, Identifiable, Codable {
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
