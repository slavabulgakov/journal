import SwiftUI
import UIKit

struct MainView: View {
    @ObservedObject var viewModel: MainViewModel

    var body: some View {
        List(viewModel.items, rowContent: { vm in
            Button(vm.title, action: vm.show)
        })
    }
}

final class MainViewModel: ObservableObject {
    @Published var items = [MainItemViewModel]()

    func add(title: String, show: @escaping () -> Void) {
        items.append(MainItemViewModel(title: "Templates", show: show))
    }
}

final class MainItemViewModel: ObservableObject, Identifiable {
    @Published var title: String
    var show: () -> Void

    init(title: String, show: @escaping () -> Void) {
        self.title = title
        self.show = show
    }
}
