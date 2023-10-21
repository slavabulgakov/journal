import UIKit
import CoreData
import SwiftUI

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private let coreData = CoreData()
    private lazy var factory = ScreenFactory(coreData: coreData)

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = JournalWindow()
        window.rootViewController = factory.makeInitialViewController()
        window.makeKeyAndVisible()
        self.window = window
        NotificationCenter.default.addObserver(forName: .displayableEntityHasBeenDeleted, object: nil, queue: .main) { [weak self] _ in
            guard let self else { return }
            window.rootViewController = self.factory.makeInitialViewController()
        }
        setupDebug()
        return true
    }
    
    func setupDebug() {
        #if !PRODUCTION
        NotificationCenter.default.addObserver(forName: .detectedMotionShake, object: nil, queue: .main, using: { [weak window, weak factory] _ in
            guard let vc = factory?.makeDebugPanel() else { return }
            window?.rootViewController?.present(vc, animated: true)
        })
        #endif
    }
}

extension NSNotification.Name {
    static let displayableEntityHasBeenDeleted = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").reset")
    static let detectedMotionShake = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").motionShake")
}
