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
        let nc = UINavigationController()
        nc.viewControllers = factory.makeInitialViewControllers()
        window.rootViewController = nc
        window.makeKeyAndVisible()
        self.window = window
        NotificationCenter.default.addObserver(forName: .displayableEntityHasBeenDeleted, object: nil, queue: .main) { [weak self] _ in
            guard let self = self else { return }
            nc.dismiss(animated: false)
            nc.setViewControllers(self.factory.makeInitialViewControllers(), animated: false)
        }
        return true
    }
}

extension NSNotification.Name {
    static let displayableEntityHasBeenDeleted = NSNotification.Name(rawValue: "\(Bundle.main.bundleIdentifier ?? "").reset")
}
