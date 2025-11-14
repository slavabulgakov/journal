import UIKit

final class RegexViewCoordinator: BaseModalCoordinator2<[String]> {
    let regex: String?
    let regexes: [String]
    let serviceLocator: ServiceLocator

    init(regex: String?, regexes: [String], serviceLocator: ServiceLocator, viewController: UIViewController, onFinish: @escaping ([String]?) -> Void) {
        self.regex = regex
        self.regexes = regexes
        self.serviceLocator = serviceLocator
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let viewModel = RegexViewModel(regex: regex, regexes: regexes, coordinator: self)
        let view = RegexView(viewModel: viewModel)
        super.start(view: view)
    }
}
