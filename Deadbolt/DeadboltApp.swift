import SwiftUI

@main
struct DeadboltApp: App {
    @State private var store = ProgressStore()
    var body: some Scene {
        WindowGroup { RootView().environment(store) }
    }
}

enum Device {
    static var ios: IOSVersion { IOSVersion(UIDevice.current.systemVersion) ?? IOSVersion("17.0")! }
}
