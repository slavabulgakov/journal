import UIKit

extension UINavigationController {
    func presentViewController(_ viewController: UIViewController, withNavigationController: Bool = true, animated: Bool = true) {
        var vc = viewController
        if withNavigationController {
            vc = UINavigationController(rootViewController: viewController)
        }
        present(vc, animated: animated)
    }

    func pushViewController(_ viewController: UIViewController) {
        pushViewController(viewController, animated: true)
    }
}
