import UIKit

final class SchemeViewCoordinator: BaseModalCoordinator<[ActionLink.Scheme]> {
    let scheme: ActionLink.Scheme?
    let schemes: [ActionLink.Scheme]
    let screenFactory: ScreenFactory

    init(scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], screenFactory: ScreenFactory, navigationController: UINavigationController, onFinish: @escaping ([ActionLink.Scheme]?) -> Void) {
        self.scheme = scheme
        self.schemes = schemes
        self.screenFactory = screenFactory
        super.init(navigationController, onFinish: onFinish)
    }

    func start() {
        let vc = screenFactory.makeSchemeView(scheme, schemes: schemes, coordinator: self)
        super.start(vc: vc)
    }
}
