import UIKit
import SwiftUI

@MainActor
final class Presenter {
    var title: String?
    weak var source: UIViewController?

    func show(_ target: UIViewController) {
        source?.show(target, sender: nil)
    }

    func present(_ target: UIViewController) {
        source?.present(target, animated: true)
    }

    func presentModal(_ target: UIViewController) {
        let nc = UINavigationController(rootViewController: target)
        source?.present(nc, animated: true)
    }

    func dismiss() {
        source?.dismiss(animated: true)
    }
    
    func dismiss(completion: @escaping () -> Void) {
        source?.dismiss(animated: true, completion: completion)
    }
}

@MainActor
func withPresenter<T: View>(make: (Presenter) -> T) -> UIViewController {
    let presenter = Presenter()
    let view = make(presenter)
    let target = UIHostingController(rootView: view, title: presenter.title)
    presenter.source = target
    return target
}

@MainActor
func withPresenter2(make: (Presenter) -> UIViewController) -> UIViewController {
    let presenter = Presenter()
    let target = make(presenter)
    presenter.source = target
    return target
}
