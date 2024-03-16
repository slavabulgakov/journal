import UIKit
import Combine

@MainActor
final class Presenter {
    weak var source: UIViewController?

    func show(_ target: UIViewController) {
        source?.show(target, sender: nil)
    }

    func present(_ target: UIViewController) {
        source?.present(target, animated: true)
    }

    func presentPicker<T>(make: @MainActor (@escaping (T) -> Void) -> UIViewController) -> AnyPublisher<T, Never> {
        let publisher = PassthroughSubject<T, Never>()
        let vc = make { pickedValue in
            self.source?.dismiss(animated: true, completion: {
                publisher.send(pickedValue)
            })
        }
        let nc = UINavigationController(rootViewController: vc)
        source?.present(nc, animated: true)
        return publisher.eraseToAnyPublisher()
    }

    func dismiss() {
        source?.dismiss(animated: true)
    }
    
    func dismiss(completion: @escaping () -> Void) {
        source?.dismiss(animated: true, completion: completion)
    }

    func back() {
        source?.navigationController?.popViewController(animated: true)
    }
}

@MainActor
func withPresenter(make: (Presenter) -> UIViewController) -> UIViewController {
    let presenter = Presenter()
    let target = make(presenter)
    presenter.source = target
    return target
}
