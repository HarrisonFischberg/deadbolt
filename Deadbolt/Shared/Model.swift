import SwiftUI

enum Level: Int, CaseIterable, Identifiable, Codable {
    case everyday = 1, secure, lockdown
    var id: Int { rawValue }
    var name: String { ["Everyday", "Secure", "Lockdown"][rawValue - 1] }
    var blurb: String {
        ["The basics. A simple deadbolt on the front door.",
         "Serious hardening for tracking, networks and accounts.",
         "Maximum restriction. Some features will stop working."][rawValue - 1]
    }
    var badge: String { ["BASICS", "STRONGER", "MOST RESTRICTIVE"][rawValue - 1] }
    var symbol: String { ["lock.fill", "lock.shield.fill", "lock.trianglebadge.exclamationmark.fill"][rawValue - 1] }
    var minutes: Int { [15, 30, 45][rawValue - 1] }
}
