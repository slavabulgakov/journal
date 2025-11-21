import UIKit

final class SchemeViewCoordinator: BaseModalCoordinator<[ActionLink.Scheme]> {
    let scheme: ActionLink.Scheme?
    let schemes: [ActionLink.Scheme]

    init(scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], viewController: UIViewController, onFinish: @escaping ([ActionLink.Scheme]?) -> Void) {
        self.scheme = scheme
        self.schemes = schemes
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let schemeViewModel = SchemeViewModel(scheme, schemes: schemes, coordinator: self)
        let view = SchemeView(viewModel: schemeViewModel)
        super.start(view: view)
    }
}
