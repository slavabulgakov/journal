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
}
