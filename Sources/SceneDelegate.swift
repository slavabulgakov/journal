import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var factory: ScreenFactory!
    private var serviceLocator: ServiceLocator!
    private var coordinator: RootCoordinator!

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
                
        let serviceManager = ServiceManager()
        serviceLocator = serviceManager
        serviceManager.register(MainModule(currentAuthor: .mainApp))
        serviceManager.register(service: serviceManager.make(factory: TrashedNotesCleaner.init))
        factory = ScreenFactory(serviceLocator)
        let nc = UINavigationController()
        nc.navigationBar.prefersLargeTitles = true
        coordinator = RootCoordinator(navigationController: nc, screenFactory: factory)
        coordinator.start()
        let window = JournalWindow(windowScene: windowScene)
        window.rootViewController = nc
        window.makeKeyAndVisible()
        self.window = window
        Task {
            for await _ in NotificationCenter.default.notifications(named: .displayableEntityHasBeenDeleted).map({ _ in }) {
                coordinator.start()
            }
        }
        setupDebug()
        handleOpenURLContexts(connectionOptions.urlContexts)
    }

    func setupDebug() {
        #if DEBUG
        Task {
            for await _ in NotificationCenter.default.notifications(named: .detectedMotionShake).map({ _ in }) {
                coordinator.showDebugPanel()
            }
        }
        #endif
    }

    func scene(_ scene: UIScene, openURLContexts urlContexts: Set<UIOpenURLContext>) {
        handleOpenURLContexts(urlContexts)
    }

    private func handleOpenURLContexts(_ urlContexts: Set<UIOpenURLContext>) {
        guard let url = urlContexts.first?.url else { return }

        // Support format:
        // fild://note?id=E621E1F8-C36C-495A-93FC-0C247A3E6E5F

        do throws(JournalError) {
            let components = try URLComponents(url: url, resolvingAgainstBaseURL: false).unwrap()
            guard components.host == "note" else { throw JournalError.unexpected() }
            let queryItems = components.queryItems ?? []
            let query = try queryItems.first(where: { $0.name == "id" }).unwrap()
            let id = try query.value.unwrap()
            let uuid = try UUID(uuidString: id).unwrap()
            let viewContext = serviceLocator.get(ContextProvider.self).viewContext
            let note = try Note.findOrFetch(in: viewContext, id: uuid).unwrap()
            coordinator.navigate(to: note)
        } catch {
            log(error)
        }
    }
}
