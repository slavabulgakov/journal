import UIKit

final class ShareViewController: UINavigationController {
    private var factory: ScreenFactory?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let factory = ScreenFactory(CoreData())
        self.factory = factory
        let viewControllers = [factory.makeMainView(), factory.makeFoldersListView()]
        setViewControllers(viewControllers, animated: false)
    }
}
