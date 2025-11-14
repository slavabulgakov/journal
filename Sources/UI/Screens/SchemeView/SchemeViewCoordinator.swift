import UIKit

final class SchemeViewCoordinator: BaseModalCoordinator2<[ActionLink.Scheme]> {
    let scheme: ActionLink.Scheme?
    let schemes: [ActionLink.Scheme]
    let serviceLocator: ServiceLocator

    init(scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], serviceLocator: ServiceLocator, viewController: UIViewController, onFinish: @escaping ([ActionLink.Scheme]?) -> Void) {
        self.scheme = scheme
        self.schemes = schemes
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let schemeViewModel = SchemeViewModel(scheme, schemes: schemes, coordinator: self)
        let view = SchemeView(viewModel: schemeViewModel)
        super.start(view: view)
    }
}
