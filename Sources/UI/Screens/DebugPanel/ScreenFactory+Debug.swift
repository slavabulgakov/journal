#if DEBUG
import UIKit
import SwiftUI

extension ScreenFactory {
    func makeDebugPanel() -> UIViewController {
        let vc = withPresenter { presenter in
            let coordinator = DebugPanelViewCoordinatorImplementation(presenter, screenFactory: self)
            let viewModel = DebugPanelViewModel(coreData, coordinator: coordinator)
            presenter.title = viewModel.title
            return DebugPanelView(viewModel: viewModel)
        }
        return UINavigationController(rootViewController: vc)
    }

    func makeDebugDuplicationView() -> UIViewController {
        UIHostingController(rootView: ListView<DebugDuplicationViewModel, DebugDuplicationListItemView>(viewModel: DebugDuplicationViewModel(coreData.viewContext)))
    }

    func makePerfomanceView() -> UIViewController {
        UIHostingController(rootView: DebugPerfomanceView(viewModel: DebugPerfomanceViewModel(coreData)))
    }
}
#endif
