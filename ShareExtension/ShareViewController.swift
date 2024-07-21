import UIKit

final class ShareViewController: UINavigationController {
    override func viewDidLoad() {
        super.viewDidLoad()
        setViewControllers([ShareRootViewController()], animated: false)
    }
}

private final class ShareRootViewController: UIViewController {
    private var factory: ScreenFactory?

    override func viewDidLoad() {
        super.viewDidLoad()
        let factory = ScreenFactory(CoreData())
        self.factory = factory
        let vc = factory.makeInitialViewController()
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

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeTap)
        )
    }

    @objc
    private func closeTap() {
        extensionContext?.completeRequest(returningItems: nil)
    }
}
