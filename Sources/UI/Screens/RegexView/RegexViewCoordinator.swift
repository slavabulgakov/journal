import UIKit

final class RegexViewCoordinator: BaseModalCoordinator<[String]> {
    let regex: String?
    let regexes: [String]
    let screenFactory: ScreenFactory

    init(regex: String?, regexes: [String], screenFactory: ScreenFactory, navigationController: UINavigationController, onFinish: @escaping ([String]?) -> Void) {
        self.regex = regex
        self.regexes = regexes
        self.screenFactory = screenFactory
        super.init(navigationController, onFinish: onFinish)
    }

    func start() {
        let vc = screenFactory.makeRegexView(regex: regex, regexes: regexes, coordinator: self)
        super.start(vc: vc)
    }
}
