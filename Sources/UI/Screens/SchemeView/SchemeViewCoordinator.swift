import UIKit

final class SchemeViewCoordinator: BaseModalCoordinator2<[ActionLink.Scheme]> {
    let scheme: ActionLink.Scheme?
    let schemes: [ActionLink.Scheme]
    let screenFactory: ScreenFactory

    init(scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], screenFactory: ScreenFactory, viewController: UIViewController, onFinish: @escaping ([ActionLink.Scheme]?) -> Void) {
        self.scheme = scheme
        self.schemes = schemes
        self.screenFactory = screenFactory
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let schemeViewModel = SchemeViewModel(scheme, schemes: schemes, coordinator: self)
        let view = SchemeView(viewModel: schemeViewModel)
        super.start(view: view)
    }
}
