import UIKit

final class SchemeViewCoordinator: BaseModalCoordinator<[CustomFieldDefinition.Scheme]> {
    let scheme: CustomFieldDefinition.Scheme?
    let schemes: [CustomFieldDefinition.Scheme]

    init(scheme: CustomFieldDefinition.Scheme?, schemes: [CustomFieldDefinition.Scheme], viewController: UIViewController, onFinish: @escaping ([CustomFieldDefinition.Scheme]?) -> Void) {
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
