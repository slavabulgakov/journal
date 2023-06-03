import UIKit
import CoreData
import SwiftUI

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private let coreData = CoreData()

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let window = JournalWindow()
        let factory = ScreenFactory(coreData: coreData)
        let nc = UINavigationController()
        nc.viewControllers = factory.makeInitialViewControllers()
        window.rootViewController = nc
        window.makeKeyAndVisible()
        self.window = window
        NotificationCenter.default.addObserver(forName: .displayableEntityHasBeenDeleted, object: nil, queue: .main) { [weak self, weak nc, weak factory] _ in
            guard let self, let nc = nc, let factory = factory else { return }
            self.resetViewControllersHierarchy(nc: nc, factory: factory)
        }
        return true
    }
    
    private func resetViewControllersHierarchy(nc: UINavigationController, factory: ScreenFactory) {
        nc.dismiss(animated: false)
        nc.setViewControllers(factory.makeInitialViewControllers(), animated: false)
    }
}

extension NSNotification.Name {
    static let displayableEntityHasBeenDeleted = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").reset")
}
