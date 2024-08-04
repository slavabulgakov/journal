import UIKit
import CoreData
import SwiftUI

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private var factory: ScreenFactory?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let factory = ScreenFactory(CoreData(), externalContent: PasteboardExternalContent())
        self.factory = factory
        let window = JournalWindow()
        window.rootViewController = factory.makeInitialViewController()
        window.makeKeyAndVisible()
        self.window = window
        NotificationCenter.default.addObserver(forName: .displayableEntityHasBeenDeleted, object: nil, queue: .main) { [weak factory] _ in
            MainActor.assumeOn {
                window.rootViewController = factory?.makeInitialViewController()
            }
        }
        setupDebug()
        return true
    }
    
    func setupDebug() {
        #if !PRODUCTION
        NotificationCenter.default.addObserver(forName: .detectedMotionShake, object: nil, queue: .main, using: { [weak window, weak factory] _ in
            MainActor.assumeOn {
                guard let vc = factory?.makeDebugPanel() else { return }
                window?.rootViewController?.present(vc, animated: true)
            }
        })
        #endif
    }
}
