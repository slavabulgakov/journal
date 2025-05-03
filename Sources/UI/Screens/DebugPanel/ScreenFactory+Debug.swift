#if DEBUG
import UIKit
import SwiftUI

extension ScreenFactory {
    func makeDebugPanel(coordinator: DebugPanelViewCoordinator) -> UIViewController {
        let viewModel = serviceLocator.make(factory: DebugPanelViewModel.init, parameters: coordinator)
        let view = DebugPanelView(viewModel: viewModel)
        return UIHostingController(rootView: view, title: viewModel.title)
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
