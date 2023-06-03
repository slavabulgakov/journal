import UIKit

final class JournalWindow: UIWindow {
    #if DEBUG
    public override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
        }
        super.motionEnded(motion, with: event)
    }
    #endif
}
