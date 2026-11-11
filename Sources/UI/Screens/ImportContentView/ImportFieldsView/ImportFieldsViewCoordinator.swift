import SwiftUI

@MainActor
final class ImportFieldsViewCoordinator: ImportContentContainerCoordinator {
    var childCoordinators = [AnyObject]()
    var serviceLocator: ServiceLocator
    var viewController: UIViewController { contentViewController }
    private weak var container: ImportContentContainer?
    private lazy var contentViewController: UIViewController = { @MainActor in
        let extractFieldsViewModel = serviceLocator.make(factory: ExtractFieldsViewModel.init)
        let folder: EntityID<Folder>? = serviceLocator.getIfAvailable(EntityID<Folder>.self)
        let viewModel = serviceLocator.make(factory: ImportFieldsViewModel.init, parameters: self, folder)
        let view = ImportFieldsView(viewModel: viewModel, extractFieldsViewModel: extractFieldsViewModel)
        return UIHostingController(rootView: NavigationStack { view })
    }()

    init(_ container: ImportContentContainer, serviceLocator: ServiceLocator) {
        self.container = container
        self.serviceLocator = serviceLocator
    }

    func start() {
        childCoordinators.removeAll(where: { $0 is ImportContentNotePickerCoordinator })
        container?.addContentViewController(vc: contentViewController)
    }
}

extension ImportFieldsViewCoordinator: ImportFieldsViewCoordinatorProtocol {
    func showNotePicker(onFinish: @escaping (PickedNote?) -> Void) {
        guard let container else { return }
        var coordinator: ImportContentNotePickerCoordinator!
        coordinator = ImportContentNotePickerCoordinator(container, serviceLocator: serviceLocator, onFinish: { [weak self, contentViewController] pickedEntity in
            onFinish(pickedEntity)
            self?.container?.bringSubviewToFront(contentViewController.view)
            self?.childCoordinators.removeAll(where: { $0 === coordinator })
            coordinator = nil
        })
        childCoordinators.append(coordinator)
        coordinator.start()
    }

    func showPremiumLimitWarning(maxFreeNotesCount: Int, activeNotesCount: Int, onFinish: @escaping (Bool) -> Void) {
        let coordinatorFactory: PremiumLimitWarningCoordinatorFactory = serviceLocator.get()
        var coordinator: PremiumLimitWarningCoordinatorProtocol!
        coordinator = coordinatorFactory(vc: viewController)
        childCoordinators.append(coordinator)
        coordinator.start(
            maxFreeItemsCount: maxFreeNotesCount,
            currentItemsCount: activeNotesCount,
            itemType: .notes,
            onFinish: { [weak self] success in
                self?.childCoordinators.removeAll(where: { $0 === coordinator })
                coordinator = nil
                onFinish(success)
            }
        )
    }

    func cancelSharing() {
        container?.cancel()
    }

    func completeSharing() {
        container?.done()
    }

    func openNoteInApp(noteId: String) throws(JournalError) {
        let url = try URL(string: "\(Constants.appScheme)://note/\(noteId)").unwrap()
        container?.open(url)
    }
}
