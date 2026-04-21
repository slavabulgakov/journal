import Foundation

extension NSNotification.Name {
    static let displayableEntityHasBeenDeleted = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").reset")
    static let detectedMotionShake = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").motionShake")
    static let debugPanelHasActivated = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").debugPanelHasActivated")
    static let feedbackHasActivated = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").feedbackHasActivated")
    static let importFromPasteboardActivated = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").importFromPasteboardActivated")
    static let importPhotoFromCameraActivated = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").importPhotoFromCameraActivated")
    static let searchActivated = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").searchActivated")
}
