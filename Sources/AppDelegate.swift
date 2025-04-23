import UIKit
import SwiftUI

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    private var factory: ScreenFactory!
    private var serviceLocator: ServiceLocator!
    private var coordinator: RootCoordinator!

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        let serviceManager = ServiceManager()
        serviceLocator = serviceManager
        serviceManager.register(MainModule(currentAuthor: .mainApp))
        serviceManager.register(service: serviceManager.make(factory: TrashedNotesCleaner.init))
        factory = ScreenFactory(serviceLocator)
        let nc = UINavigationController()
        nc.navigationBar.prefersLargeTitles = true
        coordinator = RootCoordinator(navigationController: nc, screenFactory: factory)
        coordinator.start()
        let window = JournalWindow()
        window.rootViewController = nc
        window.makeKeyAndVisible()
        self.window = window
        Task {
            for await _ in NotificationCenter.default.notifications(named: .displayableEntityHasBeenDeleted).map({ _ in }) {
                coordinator.start()
            }
        }
        setupDebug()
        return true
    }

    func setupDebug() {
        #if DEBUG
        Task {
            for await _ in NotificationCenter.default.notifications(named: .detectedMotionShake).map({ _ in }) {
                let vc = factory.makeDebugPanel()
                window?.rootViewController?.present(vc, animated: true)
            }
        }
        #endif
    }

    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        // Support format:
        // journal://note?id=E621E1F8-C36C-495A-93FC-0C247A3E6E5F

        do throws(JournalError) {
            let components = try URLComponents(url: url, resolvingAgainstBaseURL: false).unwrap()
            guard components.host == "note" else { throw JournalError.unexpected() }
            let queryItems = components.queryItems ?? []
            let query = try queryItems.first(where: { $0.name == "id" }).unwrap()
            let id = try query.value.unwrap()
            let uuid = try UUID(uuidString: id).unwrap()
            let viewContext = serviceLocator.get(ContextProvider.self).viewContext
            let note = try Note.findOrFetch(in: viewContext, id: uuid).unwrap()
            window?.rootViewController = factory.makeEditNoteViewNavigationController(note)
            return true
        } catch {
            log(error)
            return false
        }
    }
}
