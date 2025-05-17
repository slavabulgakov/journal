import SwiftUI

@MainActor
final class ShareRootCoordinator {
    weak var shareRootViewController: ShareRootViewController?
    var childCoordinators = [AnyObject]()
    private var contentViewController: UINavigationController!
    private var screenFactory: ScreenFactory
    private var coordinator: NotePickerCoordinator?

    init(shareRootViewController: ShareRootViewController, screenFactory: ScreenFactory) {
        self.shareRootViewController = shareRootViewController
        self.screenFactory = screenFactory
    }

    func start() {
        coordinator = nil
        contentViewController = screenFactory.makeShareContenView(coodinator: self)
        shareRootViewController?.addContentViewController(vc: contentViewController)
    }

    func showDebugPanel() {
        var coordinator: DebugPanelViewCoordinator!
        coordinator = DebugPanelViewCoordinator(screenFactory: screenFactory, navigationController: contentViewController, onFinish: { [weak self] _ in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}

extension ShareRootCoordinator: ShareContenViewCoordinator {
    func showNotePicker(onFinish: @escaping (Note) -> Void) {
        guard let shareRootViewController else { return }
        if let coordinator {
            coordinator.showPicker()
            return
        }
        let coordinator = NotePickerCoordinator(shareRootViewController: shareRootViewController, screenFactory: screenFactory, onFinish: { [weak shareRootViewController] note in
            if let note {
                onFinish(note)
            }
            shareRootViewController?.view.bringSubviewToFront(self.contentViewController.view)
        })
        self.coordinator = coordinator
        coordinator.start()
    }

    func cancelSharing() {
        shareRootViewController?.extensionContext?.cancelRequest(withError: CancelShareExtensionError())
    }

    func completeSharing() {
        shareRootViewController?.extensionContext?.completeRequest(returningItems: nil)
    }

    func openNoteInApp(noteId: String) throws(JournalError) {
        let url = try URL(string: "journal://note?id=\(noteId)").unwrap()
        var responder: UIResponder? = shareRootViewController
        while responder != nil {
            if let application = responder as? UIApplication {
                application.open(url)
                return
            }
            responder = responder?.next
        }
    }

    func showBrowser(_ url: Binding<URL?>, state: Published<ShareContentBrowserState?>) {
        let vc = screenFactory.makeBrowser(url, state: state, coordinator: self)
        shareRootViewController?.present(vc, animated: true)
    }

    func dismissBrowser(_ completion: (() -> Void)?) {
        shareRootViewController?.dismiss(animated: true, completion: completion)
    }
}
