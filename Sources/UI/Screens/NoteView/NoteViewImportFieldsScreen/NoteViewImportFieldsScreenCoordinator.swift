import UIKit

final class NoteViewImportFieldsScreenCoordinator: EmptyRouteModalCoordinator<[Field]> {
    private let serviceLocator: ServiceLocator
    private let externalContent: any ExternalContent

    init(_ viewController: UIViewController, externalContent: any ExternalContent, onFinish: @escaping ([Field]?) -> Void, serviceLocator: ServiceLocator) {
        self.serviceLocator = serviceLocator
        self.externalContent = externalContent
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let viewModel = serviceLocator.make(factory: ExtractFieldsViewModel.init, parameters: externalContent)
        let view = NoteViewImportFieldsScreen(coordinator: self, viewModel: viewModel)
        super.start(view: view)
    }
}
