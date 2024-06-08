import UIKit
import SwiftUI

@MainActor
final class Presenter {
    weak var source: UIViewController?

    func show(_ target: UIViewController) {
        source?.show(target, sender: nil)
    }

    func present(_ target: UIViewController) {
        source?.present(target, animated: true)
    }

    func presentAutoDismissModal<T>(onFinish: @escaping (T) -> Void, make: @MainActor (@escaping (T) -> Void) -> UIViewController) {
        let vc = make { pickedValue in
            self.source?.dismiss(animated: true, completion: {
                onFinish(pickedValue)
            })
        }
        let nc = UINavigationController(rootViewController: vc)
        source?.present(nc, animated: true)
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
protocol TitleView: View {
    var title: String { get }
}

@MainActor
func withPresenter<T: TitleView>(make: (Presenter) -> T) -> UIViewController {
    let presenter = Presenter()
    let view = make(presenter)
    let target = UIHostingController(rootView: view, title: view.title)
    presenter.source = target
    return target
}
