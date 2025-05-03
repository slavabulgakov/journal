import UIKit

extension UINavigationController {
    func presentViewController(_ viewController: UIViewController, withNavigationController: Bool = true, animated: Bool = true) {
        var nc = self
        if withNavigationController {
            nc = UINavigationController(rootViewController: viewController)
        }
        present(nc, animated: animated)
    }

    func pushViewController(_ viewController: UIViewController) {
        pushViewController(viewController, animated: true)
    }
}
