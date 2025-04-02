import Foundation

extension NSNotification.Name {
    static let displayableEntityHasBeenDeleted = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").reset")
    static let detectedMotionShake = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").motionShake")
}
