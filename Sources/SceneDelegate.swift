import UIKit
import UniformTypeIdentifiers
import CoreData
import SwiftUI
import CloudKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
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

        #if DEBUG
        if Constants.initializeCloudKitSchema {
            initializeCloudKitSchemaAndShowResult(in: windowScene)
            return
        }
        setupDebug()
        #endif

        serviceManager.register(MainModule(currentAuthor: .mainApp))
        serviceManager.register(service: serviceManager.make(factory: TrashedNotesCleaner.init))
        let nc = UINavigationController()
        nc.navigationBar.prefersLargeTitles = true
        coordinator = serviceManager.make(factory: RootCoordinator.init, parameters: nc)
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
        handleOpenURLContexts(connectionOptions.urlContexts)
    }

#if DEBUG
    private func setupDebug() {
        Task {
            for await _ in NotificationCenter.default.notifications(named: .detectedMotionShake).map({ _ in }) {
                coordinator.showDebugPanel()
            }
        }
    }

    private func initializeCloudKitSchemaAndShowResult(in windowScene: UIWindowScene) {
        let fileManager = JournalFileManager()
        let provider = PersistentContainerProvider(fileManager, currentAuthor: .mainApp)
        let container = provider.makePersistentContainer() as! NSPersistentCloudKitContainer
        let serviceManager = ServiceManager()
        serviceLocator = serviceManager
        serviceManager.register(service: container)
        let message: String
        if let error = initializeCloudKitSchema(for: container) {
            message = error.localizedDescription
        } else {
            message = "Cloud Kit Schema succesfully initialized."
        }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UIHostingController(rootView: Text(message))
        window.makeKeyAndVisible()
        self.window = window
    }

    private func initializeCloudKitSchema(for container: NSPersistentCloudKitContainer) -> Error? {
        do {
            try container.initializeCloudKitSchema(options: [])
        } catch let error as NSError {
            guard let encounteredErrors = error.userInfo["encounteredErrors"] as? [CKError],
                  let error = encounteredErrors.first,
                  error.code == .partialFailure else { return error }
            for (_, error) in error.partialErrorsByItemID ?? [:] {
                if let error = error as? CKError, error.code == .zoneNotFound {
                    do {
                        try container.initializeCloudKitSchema(options: [])
                        return nil
                    } catch {
                        return error
                    }
                }
            }
        }
        return nil
    }
#endif

    func scene(_ scene: UIScene, openURLContexts urlContexts: Set<UIOpenURLContext>) {
        handleOpenURLContexts(urlContexts)
    }

    private func handleOpenURLContexts(_ urlContexts: Set<UIOpenURLContext>) {
        guard let url = urlContexts.first?.url else { return }

        // Support format:
        // fild://note?id=E621E1F8-C36C-495A-93FC-0C247A3E6E5F

        do throws(JournalError) {
            let components = try URLComponents(url: url, resolvingAgainstBaseURL: false).unwrap()
            if components.scheme == "fild" {
                guard components.host == "note" else { throw JournalError.unexpected() }
                let queryItems = components.queryItems ?? []
                let query = try queryItems.first(where: { $0.name == "id" }).unwrap()
                let id = try query.value.unwrap()
                let uuid = try UUID(uuidString: id).unwrap()
                let viewContext = serviceLocator.get(ContextProvider.self).viewContext
                let note = try Note.findOrFetch(in: viewContext, id: uuid).unwrap()
                coordinator.navigate(to: note)
                return
            }

            if let uti = try JournalError.wrap(url.resourceValues(forKeys: [.contentTypeKey])).contentType, uti.conforms(to: .fild) {
                guard url.startAccessingSecurityScopedResource() else { return }
                let externalContentItems: [UTType: ExternalContentItem] = [.fild: .fileURL(url)]
                coordinator.showImportContentView(PrefilledExternalContent(externalContentItems))
                url.stopAccessingSecurityScopedResource()
                return
            }
        } catch {
            log(error)
        }
    }
}
