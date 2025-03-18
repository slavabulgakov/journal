#if DEBUG
import UIKit
import SwiftUI

extension ScreenFactory {
    func makeDebugPanel() -> UIViewController {
        let vc = withPresenter { presenter in
            let coordinator = DebugPanelViewCoordinatorImplementation(presenter, screenFactory: self)
            let viewModel = serviceLocator.make(factory: DebugPanelViewModel.init, parameters: coordinator)
            presenter.title = viewModel.title
            return DebugPanelView(viewModel: viewModel)
        }
        return UINavigationController(rootViewController: vc)
    }

    func makeDebugDuplicationView() -> UIViewController {
        let viewModel = serviceLocator.make(factory: DebugDuplicationViewModel.init)
        let listView = ListView<DebugDuplicationViewModel, DebugDuplicationListItemView>(viewModel: viewModel)
            .withToolbarButton(title: "Generate", onTap: viewModel.generate)
        return UIHostingController(rootView: listView)
    }

    func makePerfomanceView() -> UIViewController {
        let viewModel = serviceLocator.make(factory: DebugPerfomanceViewModel.init)
        return UIHostingController(rootView: DebugPerfomanceView(viewModel: viewModel))
    }
}
#endif
