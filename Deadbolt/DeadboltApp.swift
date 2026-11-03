import SwiftUI

@main
struct DeadboltApp: App {
    var body: some Scene {
        WindowGroup { ConceptRoot() }
    }
}

/// Launch arguments for design capture: `-screen picker|step`.
enum Launch {
    static var screen: String {
        let a = ProcessInfo.processInfo.arguments
        if let i = a.firstIndex(of: "-screen"), i + 1 < a.count { return a[i + 1] }
        return "picker"
    }
}
