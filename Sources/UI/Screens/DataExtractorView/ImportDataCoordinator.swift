import UIKit

final class ImportDataCoordinator: BaseModalCoordinator<[String: String]>, DataExtractorViewCoordinator, FieldPickerViewCoordinator {
    private let actionLink: ActionLink
    private let data: Data
    private let screenFactory: ScreenFactory
    
    init(navigationController: UINavigationController, screenFactory: ScreenFactory, actionLink: ActionLink, data: Data, onFinish: @escaping ([String: String]?) -> Void) {
        self.screenFactory = screenFactory
        self.actionLink = actionLink
        self.data = data
        super.init(navigationController, onFinish: onFinish)
    }
    
    func start() {
        let vc = screenFactory.makeFieldPickerView(data: data, coordinator: self)
        super.start(vc: vc)
    }
    
    func showDataExtractor(text: String) {
        let vc = screenFactory.makeDataExtractorView(actionLink: actionLink, text: text, coordinator: self)
        navigationController.pushViewController(vc)
    }
}
