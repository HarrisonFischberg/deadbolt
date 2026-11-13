import SwiftUI

@main
struct DeadboltApp: App {
    @State private var store = ProgressStore()
    @Environment(\.scenePhase) private var scenePhase
    var body: some Scene {
        WindowGroup {
            RootView().environment(store)
                .onChange(of: scenePhase, initial: true) { _, p in if p == .active { store.refresh() } }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.protectedDataDidBecomeAvailableNotification)) { _ in store.refresh() }
        }
    }
}

enum Device {
    static var ios: IOSVersion { IOSVersion(UIDevice.current.systemVersion) ?? IOSVersion("17.0")! }
}
