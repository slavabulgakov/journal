import SwiftUI

@MainActor
final class ShareContenViewCoordinator: ShareRootViewCoordinatorProtocol {
    private var childCoordinators = [AnyObject]()
    private var screenFactory: ScreenFactory
    private weak var shareRootViewController: ShareRootViewController?
    private lazy var contentViewController: UINavigationController = screenFactory.makeShareContenView(coodinator: self)

    init(_ shareRootViewController: ShareRootViewController, screenFactory: ScreenFactory) {
        self.shareRootViewController = shareRootViewController
        self.screenFactory = screenFactory
    }

    func start() {
        childCoordinators.removeAll(where: { $0 is NotePickerCoordinator })
        shareRootViewController?.addContentViewController(vc: contentViewController)
    }
}

#if DEBUG
extension ShareContenViewCoordinator {
    func showDebugPanel() {
        var coordinator: DebugPanelViewCoordinator!
        coordinator = DebugPanelViewCoordinator(screenFactory: screenFactory, navigationController: contentViewController, onFinish: { [weak self] _ in
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }
}
#endif

extension ShareContenViewCoordinator: ShareContenViewCoordinatorProtocol {
    func showNotePicker(onFinish: @escaping (Note) -> Void) {
        guard let shareRootViewController else { return }
        if let coordinator = childCoordinators.lazy.compactMap({ $0 as? NotePickerCoordinator }).first {
            coordinator.showPicker()
            return
        }
        let coordinator = NotePickerCoordinator(shareRootViewController, screenFactory: screenFactory, onFinish: { [weak shareRootViewController, contentViewController] note in
            if let note {
                onFinish(note)
            }
            shareRootViewController?.view.bringSubviewToFront(contentViewController.view)
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func cancelSharing() {
        shareRootViewController?.extensionContext?.cancelRequest(withError: CancelShareExtensionError())
    }

    func completeSharing() {
        shareRootViewController?.extensionContext?.completeRequest(returningItems: nil)
    }

    func openNoteInApp(noteId: String) throws(JournalError) {
        let url = try URL(string: "fild://note?id=\(noteId)").unwrap()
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

    func dismissBrowser() {
        shareRootViewController?.dismiss(animated: true)
    }

    func dismissBrowser() async {
        guard shareRootViewController?.presentedViewController != nil else { return }
        await withCheckedContinuation { continuation in
            shareRootViewController?.dismiss(animated: true, completion: {
                continuation.resume()
            })
        }
    }
}
