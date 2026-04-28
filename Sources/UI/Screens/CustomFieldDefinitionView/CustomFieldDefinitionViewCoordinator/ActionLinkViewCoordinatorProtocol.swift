import UIKit

@MainActor
protocol CustomFieldDefinitionViewCoordinatorProtocol: AnyObject, TransformConfigViewCoordinator {
    var viewController: UIViewController { get }
    var childCoordinators: [AnyObject] { get set }
    var router: Router { get }
    func show(_ scheme: CustomFieldDefinition.Scheme?, schemes: [CustomFieldDefinition.Scheme], onFinish: @escaping ([CustomFieldDefinition.Scheme]) -> Void)
    func editRegex(_ regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void)
    func showTransformConfigView()
    func dismissAndReturn(_ result: CustomFieldDefinition)
    func dismiss()
    func shareFile(_ url: URL)
}
