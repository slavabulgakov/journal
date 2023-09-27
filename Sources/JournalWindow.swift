import UIKit

final class JournalWindow: UIWindow {
    #if !PRODUCTION
    public override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            NotificationCenter.default.post(name: .detectedMotionShake, object: nil)
        }
        super.motionEnded(motion, with: event)
    }
    #endif
}
