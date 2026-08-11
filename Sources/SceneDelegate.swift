import UIKit
import UniformTypeIdentifiers
import CoreData
import SwiftUI
import CloudKit
import AmplitudeSwift

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var serviceLocator: ServiceLocator!
    private var coordinator: RootCoordinator!
    private var displayableEntityHasBeenDeletedTask: Task<Void, Never>?
    private var detectedMotionShakeTask: Task<Void, Never>?
    private var debugPanelHasActivatedTask: Task<Void, Never>?
    private var feedbackHasActivatedTask: Task<Void, Never>?
    private var amplitude: Amplitude?

    deinit {
        displayableEntityHasBeenDeletedTask?.cancel()
        displayableEntityHasBeenDeletedTask = nil
        detectedMotionShakeTask?.cancel()
        detectedMotionShakeTask = nil
        debugPanelHasActivatedTask?.cancel()
        debugPanelHasActivatedTask = nil
        feedbackHasActivatedTask?.cancel()
        feedbackHasActivatedTask = nil
    }

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        UserDefaults.appGroup.registerDefaults()
        guard let windowScene = scene as? UIWindowScene else { return }

        let serviceManager = ServiceManager()
        serviceLocator = serviceManager

        #if DEBUG
        if Constants.initializeCloudKitSchema {
            initializeCloudKitSchemaAndShowResult(in: windowScene)
            return
        }
        #endif
        subscribeOnNotificationCenter()
        serviceManager.register(MainModule(currentAuthor: .mainApp))
        serviceManager.register(service: serviceManager.make(factory: TrashedNotesCleaner.init))
        let window = JournalWindow(windowScene: windowScene)
        coordinator = serviceManager.make(factory: RootCoordinator.init, parameters: window)
        coordinator.start()
        window.makeKeyAndVisible()
        self.window = window
        displayableEntityHasBeenDeletedTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .displayableEntityHasBeenDeleted).map({ _ in }) {
                self?.coordinator.navigateToAllNotesScreen()
            }
        }
        handleOpenURLContexts(connectionOptions.urlContexts)
        if let shortcutItem = connectionOptions.shortcutItem {
            _ = handleShortcut(shortcutItem)
        }

        let configuration = Configuration(apiKey: "***", logLevel: .debug, serverZone: .EU)

        let amplitude = Amplitude(configuration: configuration)
        amplitude.track(
            eventType: "TestButton Clicked",
            eventProperties: ["my event prop key": "my event prop value"]
        )
        self.amplitude = amplitude
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        configureShortcutItems()
    }

    private func configureShortcutItems() {
        var shortcutItems: [UIApplicationShortcutItem] = []
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            shortcutItems.append(.init(
                type: ShortcutItemType.camera.rawValue,
                localizedTitle: "Camera",
                localizedSubtitle: "Import picture or video",
                icon: .init(type: .capturePhoto),
                userInfo: nil
            ))
        }
        shortcutItems.append(.init(
            type: ShortcutItemType.pasteboard.rawValue,
            localizedTitle: "Pasteboard",
            localizedSubtitle: "Paste and import",
            icon: .init(systemImageName: "document.on.clipboard"),
            userInfo: nil
        ))
        if #available(iOS 17, *) {
            shortcutItems.append(.init(
                type: ShortcutItemType.search.rawValue,
                localizedTitle: "Search",
                localizedSubtitle: nil,
                icon: .init(type: .search),
                userInfo: nil
            ))
        }
        UIApplication.shared.shortcutItems = shortcutItems
    }

    func windowScene(_ windowScene: UIWindowScene, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        let handled = handleShortcut(shortcutItem)
        completionHandler(handled)
    }

    private func handleShortcut(_ shortcutItem: UIApplicationShortcutItem) -> Bool {
        guard let item = ShortcutItemType(rawValue: shortcutItem.type) else {
            log(.unexpected())
            return false
        }
        switch item {
        case .pasteboard:
            Task {
                await Task.yield()
                NotificationCenter.default.post(name: .importFromPasteboardActivated, object: nil)
            }
        case .camera:
            coordinator.navigateToSettingsScreen()
            Task {
                do {
                    try await Task.sleep(nanoseconds: NSEC_PER_SEC / 2)
                } catch {
                    return
                }
                NotificationCenter.default.post(name: .importPhotoFromCameraActivated, object: nil)
            }
        case .search:
            coordinator.navigateToAllNotesScreen()
            Task {
                do {
                    try await Task.sleep(nanoseconds: NSEC_PER_SEC / 2)
                } catch {
                    return
                }
                NotificationCenter.default.post(name: .searchActivated, object: nil)
            }
        }
        return true
    }

    private func subscribeOnNotificationCenter() {
        detectedMotionShakeTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .detectedMotionShake).map({ _ in }) {
                if UserDefaults.appGroup.bool(forKey: Constants.isShakeToFeedbackEnabled) {
                    self?.coordinator.showFeedbackPrompt()
                }
            }
        }
        debugPanelHasActivatedTask = Task { [weak self] in
            for await _ in NotificationCenter.default.notifications(named: .debugPanelHasActivated).map({ _ in }) {
                self?.coordinator.showDebugPanel()
            }
        }
        feedbackHasActivatedTask = Task { [weak self] in
            for await config in NotificationCenter.default.notifications(named: .feedbackHasActivated).map(FeedbackScreenConfig.init) {
                self?.coordinator.showFeedback(showShakeToFeedbackToggle: config.showShakeToFeedbackToggle)
            }
        }
    }

#if DEBUG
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
            message = "Cloud Kit Schema successfully initialized."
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
                coordinator.show(note)
                return
            }

            if let uti = try url.secure.resourceValues(forKeys: [.contentTypeKey]).contentType,
               uti.conforms(to: .fild) {
                coordinator.showImportContentView(PrefilledExternalContent([.fild: .fileURL(url)]))
                return
            }
        } catch {
            window?.rootViewController?.presentError(error)
        }
    }
}

enum ShortcutItemType: String {
    case pasteboard = "com.slavabulgakov.fild.pasteboard"
    case camera = "com.slavabulgakov.fild.camera"
    case search = "com.slavabulgakov.fild.search"
}
