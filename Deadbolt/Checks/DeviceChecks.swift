import LocalAuthentication

/// The only things iOS lets an app verify. Everything else is self-reported.
protocol DeviceChecking {
    var hasPasscode: Bool { get }
    var iosVersion: IOSVersion { get }
}

struct LiveDeviceChecks: DeviceChecking {
    var hasPasscode: Bool {
        var error: NSError?
        return LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }
    var iosVersion: IOSVersion { Device.ios }
}

enum Verification {
    /// nil: the step can't be verified. Otherwise whether the device currently satisfies it.
    static func result(for step: Step, checks: DeviceChecking, latestKnownIOS: IOSVersion?) -> Bool? {
        switch step.verify {
        case .manual, .biometrics: return nil
        case .passcode: return checks.hasPasscode
        // Only "behind" is knowable: the bundled version goes stale, so being at or past it proves nothing.
        case .iosUpToDate: return latestKnownIOS.flatMap { checks.iosVersion < $0 ? false : nil }
        }
    }
}

extension ContentStore {
    var latestKnownIOS: IOSVersion? { catalog.latestKnownIOS.flatMap(IOSVersion.init) }
}
