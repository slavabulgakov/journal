#if DEBUG
import UIKit
import SwiftUI

extension ScreenFactory {
    func makeDebugPanel(coordinator: DebugPanelViewCoordinatorImplementation) -> UIViewController {
        withPresenter { presenter in
            let viewModel = serviceLocator.make(factory: DebugPanelViewModel.init, parameters: coordinator)
            presenter.title = viewModel.title
            return DebugPanelView(viewModel: viewModel)
        }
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
