import UIKit

protocol ShareContentContainer: UIViewController {
    var coordinator: ShareContentContainerCoordinator? { get set }
    var serviceLocator: ServiceLocator { get }
    func start()
    func addContentViewController(vc: UIViewController)
    func bringSubviewToFront(_ view: UIView)
    func cancel()
    func done()
    func open(_ url: URL)
}

extension ShareContentContainer {
    func start() {
        let externalContent: ExternalContent = serviceLocator.get()
        if externalContent.hasContentConforming(to: FildRequest()) {
            coordinator = serviceLocator.make(factory: ShareActionLinkViewCoordinator.init, parameters: self)
        } else {
            coordinator = serviceLocator.make(factory: ShareContentViewCoordinator.init, parameters: self)
        }
        coordinator?.start()
    }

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

    func bringSubviewToFront(_ view: UIView) {
        self.view.bringSubviewToFront(view)
    }
}
