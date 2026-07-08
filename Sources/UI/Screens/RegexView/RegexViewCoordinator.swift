import UIKit

final class RegexViewCoordinator: EmptyRouteModalCoordinator<[String]> {
    let regex: String?
    let regexes: [String]

    init(regex: String?, regexes: [String], viewController: UIViewController, onFinish: @escaping ([String]?) -> Void) {
        self.regex = regex
        self.regexes = regexes
        super.init(viewController, onFinish: onFinish)
    }

    func start() {
        let viewModel = RegexViewModel(regex: regex, regexes: regexes, coordinator: self)
        let view = RegexView(viewModel: viewModel)
        super.start(view: view)
    }
}
