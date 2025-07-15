import SwiftUI

@MainActor
final class ShareContentViewCoordinator: ShareContentContainerCoordinator {
    var childCoordinators = [AnyObject]()
    var screenFactory: ScreenFactory
    var navigationController: UINavigationController { contentViewController }
    private weak var shareContentContainer: ShareContentContainer?
    private lazy var contentViewController: UINavigationController = screenFactory.makeShareContenView(coodinator: self)

    init(_ shareContentContainer: ShareContentContainer, screenFactory: ScreenFactory) {
        self.shareContentContainer = shareContentContainer
        self.screenFactory = screenFactory
    }

    func start() {
        childCoordinators.removeAll(where: { $0 is ShareContentNotePickerCoordinator })
        shareContentContainer?.addContentViewController(vc: contentViewController)
    }
}

extension ShareContentViewCoordinator: ShareContenViewCoordinatorProtocol {
    func showNotePicker(onFinish: @escaping (PickedNote) -> Void) {
        guard let shareContentContainer else { return }
        if let coordinator = childCoordinators.lazy.compactMap({ $0 as? ShareContentNotePickerCoordinator }).first {
            coordinator.showPicker()
            return
        }
        let coordinator = ShareContentNotePickerCoordinator(shareContentContainer, screenFactory: screenFactory, onFinish: { [weak shareContentContainer, contentViewController] pickedEntity in
            if let pickedEntity {
                onFinish(pickedEntity)
            }
            shareContentContainer?.bringSubviewToFront(contentViewController.view)
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func cancelSharing() {
        shareContentContainer?.cancel()
    }

    func completeSharing() {
        shareContentContainer?.done()
    }

    func openNoteInApp(noteId: String) throws(JournalError) {
        let url = try URL(string: "fild://note?id=\(noteId)").unwrap()
        shareContentContainer?.open(url)
    }

    func showWebBrowser(_ url: Binding<URL?>, state: Published<ShareContentWebBrowserState?>) {
        let vc = screenFactory.makeWebBrowser(url, state: state, coordinator: self)
        shareContentContainer?.present(vc, animated: true)
    }

    func dismissWebBrowser() {
        shareContentContainer?.dismiss(animated: true)
    }

    func dismissWebBrowser() async {
        guard shareContentContainer?.presentedViewController != nil else { return }
        await withCheckedContinuation { continuation in
            shareContentContainer?.dismiss(animated: true, completion: {
                continuation.resume()
            })
        }
    }
}
