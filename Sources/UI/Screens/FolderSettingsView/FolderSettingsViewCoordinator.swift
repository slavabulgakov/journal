import UIKit
import SwiftUI

final class FolderSettingsViewCoordinator: BaseModalCoordinator<Folder> {
    var coordinator: FolderTemplatePickerCoordinator?
    let screenFactory: ScreenFactory
    let folder: Folder?

    init(navigationController: UINavigationController, screenFactory: ScreenFactory, folder: Folder?, onFinish: @escaping (Folder?) -> Void) {
        self.screenFactory = screenFactory
        self.folder = folder
        super.init(navigationController, onFinish: onFinish)
    }

    func showTemplatePicker(onFinish: @escaping (Note) -> Void) {
        coordinator = FolderTemplatePickerCoordinator(navigationController: navigationController, screenFactory: screenFactory, onFinish: { [weak self] note in
            if let note {
                onFinish(note)
            }
            self?.coordinator = nil
        })
        coordinator?.start()
    }

    func start() {
//        let vc = screenFactory.makeFolderView(folder, coordinator: self)
//        super.start(vc: vc)
    }
}

final class FolderSettingsViewCoordinator2: BaseModalCoordinator2<Folder>, ObservableObject {
//    var coordinator: FolderTemplatePickerCoordinator?
    let screenFactory: ScreenFactory
    let serviceLocator: ServiceLocator
    let folder: Folder?
    @Published var path = NavigationPath()

    init(viewController: UIViewController, screenFactory: ScreenFactory, serviceLocator: ServiceLocator, folder: Folder?, onFinish: @escaping (Folder?) -> Void) {
        self.screenFactory = screenFactory
        self.serviceLocator = serviceLocator
        self.folder = folder
        super.init(viewController, onFinish: onFinish)
    }

    func showTemplatePicker(onFinish: @escaping (Note) -> Void) {
//        coordinator = FolderTemplatePickerCoordinator(navigationController: navigationController, screenFactory: screenFactory, onFinish: { [weak self] note in
//            if let note {
//                onFinish(note)
//            }
//            self?.coordinator = nil
//        })
//        coordinator?.start()
    }

    func start() {
        let rootView = RootView2(coordinator: self) {
            let viewModel = serviceLocator.make(factory: FolderSettingsViewModel.init, parameters: self, folder)
            return FolderSettingsView(viewModel: viewModel)
        }
        let vc = UIHostingController(rootView: rootView)
        super.start(vc: vc)
    }

    @ViewBuilder
    private func destination(for screen: Screen) -> some View {
        EmptyView()
    }

    struct RootView2<Content: View>: View {
        @ObservedObject var coordinator: FolderSettingsViewCoordinator2
        var content: Content

        init(coordinator: FolderSettingsViewCoordinator2, @ViewBuilder content: () -> Content) {
            self.coordinator = coordinator
            self.content = content()
        }

        var body: some View {
            NavigationStack(path: $coordinator.path) {
                content
                    .navigationDestination(for: Screen.self) { screen in
                        coordinator.destination(for: screen)
                    }
            }
        }
    }
}

@MainActor
class FooCoordinator<T: View>: ObservableObject {
    @Published var path = NavigationPath()
    struct RootView2: View {
        @ObservedObject var coordinator: FooCoordinator<T>
        var content: T

        init(coordinator: FooCoordinator<T>, @ViewBuilder content: () -> T) {
            self.coordinator = coordinator
            self.content = content()
        }

        var body: some View {
            NavigationStack(path: $coordinator.path) {
                content
                    .navigationDestination(for: Screen.self) { screen in
                        coordinator.destination(for: screen)
                    }
            }
        }
    }

    @ViewBuilder
    func destination(for screen: Screen) -> some View {
        EmptyView()
    }

    func makeController(view: T) -> UIViewController {
        let rootView = RootView2(coordinator: self) {
            view
        }
        return UIHostingController(rootView: rootView)
    }
}
