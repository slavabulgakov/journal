import UIKit

protocol ImportContentContainer: UIViewController {
    func addContentViewController(vc: UIViewController)
    func removeContentViewController(vc: UIViewController)
    func bringSubviewToFront(_ view: UIView)
    func cancel()
    func done()
    func open(_ url: URL)
}

extension ImportContentContainer {
    func addContentViewController(vc: UIViewController) {
        addChild(vc)
        vc.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(vc.view)
        NSLayoutConstraint.activate([
            vc.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            vc.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            vc.view.topAnchor.constraint(equalTo: view.topAnchor),
            vc.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        vc.didMove(toParent: self)
    }

    func removeContentViewController(vc: UIViewController) {
        vc.willMove(toParent: nil)
        vc.view.removeFromSuperview()
        vc.removeFromParent()
    }

    func bringSubviewToFront(_ view: UIView) {
        self.view.bringSubviewToFront(view)
    }

    func open(_ url: URL) {
        var responder: UIResponder? = self
        while responder != nil {
            if let application = responder as? UIApplication {
                application.open(url)
                return
            }
            responder = responder?.next
        }
    }
}
