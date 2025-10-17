import SwiftUI

@MainActor
final class ImportFieldsViewCoordinator: ImportContentContainerCoordinator {
    var childCoordinators = [AnyObject]()
    var screenFactory: ScreenFactory
    var navigationController: UINavigationController { contentViewController }
    private weak var сontainer: ImportContentContainer?
    private lazy var contentViewController: UINavigationController = screenFactory.makeImportFieldsView(coodinator: self)

    init(_ сontainer: ImportContentContainer, screenFactory: ScreenFactory) {
        self.сontainer = сontainer
        self.screenFactory = screenFactory
    }

    func start() {
        childCoordinators.removeAll(where: { $0 is ImportContentNotePickerCoordinator })
        сontainer?.addContentViewController(vc: contentViewController)
    }
}

extension ImportFieldsViewCoordinator: ImportFieldsViewCoordinatorProtocol {
    func showNotePicker(onFinish: @escaping (PickedNote) -> Void) {
        guard let сontainer else { return }
        if let coordinator = childCoordinators.lazy.compactMap({ $0 as? ImportContentNotePickerCoordinator }).first {
            coordinator.showPicker()
            return
        }
        let coordinator = ImportContentNotePickerCoordinator(сontainer, screenFactory: screenFactory, onFinish: { [weak сontainer, contentViewController] pickedEntity in
            if let pickedEntity {
                onFinish(pickedEntity)
            }
            сontainer?.bringSubviewToFront(contentViewController.view)
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func cancelSharing() {
        сontainer?.cancel()
    }

    func completeSharing() {
        сontainer?.done()
    }

    func openNoteInApp(noteId: String) throws(JournalError) {
        let url = try URL(string: "fild://note?id=\(noteId)").unwrap()
        сontainer?.open(url)
    }

    func showWebView(_ url: Binding<URL?>, state: Published<ImportFieldsWebViewState?>) {
        let vc = screenFactory.makeImportFieldsWebView(url, state: state, coordinator: self)
        сontainer?.present(vc, animated: true)
    }

    func dismissWebView() {
        сontainer?.dismiss(animated: true)
    }

    func dismissWebView() async {
        guard сontainer?.presentedViewController != nil else { return }
        await withCheckedContinuation { continuation in
            сontainer?.dismiss(animated: true, completion: {
                continuation.resume()
            })
        }
    }
}
