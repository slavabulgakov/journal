import UIKit
import CoreData
import SwiftUI

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private var factory: ScreenFactory?
    private var serviceLocator: ServiceLocator?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let serviceManager = ServiceManager()
        let externalContent = PasteboardExternalContent()
        serviceManager.register(MainModule(currentAuthor: .mainApp, externalContent: externalContent))
        serviceManager.register(service: serviceManager.make(factory: TrashedNotesCleaner.init))
        let factory = ScreenFactory(serviceManager)
        serviceLocator = serviceManager
        self.factory = factory
        let window = JournalWindow()
        window.rootViewController = factory.makeInitialViewController()
        window.makeKeyAndVisible()
        self.window = window
        Task {
            for await _ in NotificationCenter.default.notifications(named: .displayableEntityHasBeenDeleted).map({ _ in }) {
                window.rootViewController = factory.makeInitialViewController()
            }
        }
        setupDebug()
        return true
    }

    func setupDebug() {
        #if DEBUG
        Task {
            for await _ in NotificationCenter.default.notifications(named: .detectedMotionShake).map({ _ in }) {
                guard let vc = factory?.makeDebugPanel() else { return }
                window?.rootViewController?.present(vc, animated: true)
            }
        }
        #endif
    }
}
