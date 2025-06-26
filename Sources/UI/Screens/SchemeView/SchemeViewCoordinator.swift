import UIKit

final class SchemeViewCoordinator: BaseModalCoordinator<[String: ActionLink.Scheme]> {
    let scheme: ActionLink.Scheme?
    let schemes: [String: ActionLink.Scheme]
    let screenFactory: ScreenFactory

    init(scheme: ActionLink.Scheme?, schemes: [String: ActionLink.Scheme], screenFactory: ScreenFactory, navigationController: UINavigationController, onFinish: @escaping ([String: ActionLink.Scheme]?) -> Void) {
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
