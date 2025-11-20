import SwiftUI

@MainActor
final class ImportFieldsViewCoordinator: ImportContentContainerCoordinator {
    var childCoordinators = [AnyObject]()
    var serviceLocator: ServiceLocator
    var viewController: UIViewController { contentViewController }
    private weak var container: ImportContentContainer?
    private lazy var contentViewController: UIViewController = {
        let viewModel = MainActor.sync { serviceLocator.make(factory: ImportFieldsViewModel.init, parameters: self) }
        let view = ImportFieldsView(viewModel: viewModel)
        return NavigationStackCoordinator().makeViewController(content: view, destination: { _ in })
    }()

    init(_ сontainer: ImportContentContainer, serviceLocator: ServiceLocator) {
        self.container = сontainer
        self.serviceLocator = serviceLocator
    }

    func start() {
        childCoordinators.removeAll(where: { $0 is ImportContentNotePickerCoordinator })
        container?.addContentViewController(vc: contentViewController)
    }
}

extension ImportFieldsViewCoordinator: ImportFieldsViewCoordinatorProtocol {
    func showNotePicker(onFinish: @escaping (PickedNote) -> Void) {
        guard let container else { return }
        if let coordinator = childCoordinators.lazy.compactMap({ $0 as? ImportContentNotePickerCoordinator }).first {
            coordinator.showPicker()
            return
        }
        let coordinator = ImportContentNotePickerCoordinator(container, serviceLocator: serviceLocator, onFinish: { [weak container, contentViewController] pickedEntity in
            if let pickedEntity {
                onFinish(pickedEntity)
            }
            container?.bringSubviewToFront(contentViewController.view)
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func cancelSharing() {
        container?.cancel()
    }

    func completeSharing() {
        container?.done()
    }

    func openNoteInApp(noteId: String) throws(JournalError) {
        let url = try URL(string: "fild://note?id=\(noteId)").unwrap()
        container?.open(url)
    }
}
