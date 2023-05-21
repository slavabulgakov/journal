import UIKit
import CoreData
import SwiftUI

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private let coreData = CoreData()

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow()
        let factory = ScreenFactory(context: coreData.viewContext)
        let nc = UINavigationController()
        nc.viewControllers = [factory.makeMainView(), factory.makeTemplatesListView()]
        window?.rootViewController = nc
        window?.makeKeyAndVisible()
        return true
    }
}
