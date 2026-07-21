import UIKit

final class NoteViewImportFieldsScreenCoordinator: EmptyRouteModalCoordinator<[Field]> {
    private let serviceLocator: ServiceLocator

    init(_ viewController: UIViewController, onFinish: @escaping ([Field]?) -> Void, serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let viewModel = serviceLocator.make(factory: ExtractFieldsViewModel.init, parameters: EmptyExternalContent())
        let view = NoteViewImportFieldsScreen(coordinator: self, viewModel: viewModel)
        super.start(view: view)
    }
}
