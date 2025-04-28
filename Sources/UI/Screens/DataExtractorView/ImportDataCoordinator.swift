import UIKit

final class ImportDataCoordinator: DataExtractorViewCoordinator, FieldPickerViewCoordinator {
    private let actionLink: ActionLink
    private let data: Data
    private let navigationController: UINavigationController
    private let screenFactory: ScreenFactory
    private let onFinish: ([String: String]?) -> Void
    private var modalNavigationController: UINavigationController?
    
    init(navigationController: UINavigationController, screenFactory: ScreenFactory, actionLink: ActionLink, data: Data, onFinish: @escaping ([String: String]?) -> Void) {
        self.navigationController = navigationController
        self.screenFactory = screenFactory
        self.actionLink = actionLink
        self.data = data
        self.onFinish = onFinish
    }
    
    func start() {
        let vc = screenFactory.makeFieldPickerView(data: data, coordinator: self)
        let nc = UINavigationController(rootViewController: vc)
        navigationController.present(nc, animated: true)
        modalNavigationController = nc
    }
    
    func showDataExtractor(text: String) {
        let vc = screenFactory.makeDataExtractorView(actionLink: actionLink, text: text, coordinator: self)
        modalNavigationController?.pushViewController(vc, animated: true)
    }
    
    func dismiss() {
        navigationController.dismiss(animated: true, completion: { self.onFinish(nil) })
    }
    
    func dismissAndReturn(_ result: [String: String]) {
        navigationController.dismiss(animated: true) {
            self.onFinish(result)
        }
    }
}
