import SwiftUI

@MainActor
final class ImportFieldsViewCoordinator: ImportContentContainerCoordinator {
    var childCoordinators = [AnyObject]()
    var serviceLocator: ServiceLocator
    var viewController: UIViewController { contentViewController }
    private weak var сontainer: ImportContentContainer?
    private lazy var contentViewController: UIViewController = {
        let viewModel = MainActor.assumeIsolated { serviceLocator.make(factory: ImportFieldsViewModel.init, parameters: self) }
        let view = ImportFieldsView(viewModel: viewModel)
        return NavigationStackCoordinator().makeViewController(content: view, destination: { _ in })
    }()

    init(_ сontainer: ImportContentContainer, serviceLocator: ServiceLocator) {
        self.сontainer = сontainer
        self.serviceLocator = serviceLocator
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
        let coordinator = ImportContentNotePickerCoordinator(сontainer, serviceLocator: serviceLocator, onFinish: { [weak сontainer, contentViewController] pickedEntity in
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
