import SwiftUI

struct MainListView: View {
    private let viewModel: MainListViewModel

    init(viewModel: MainListViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        List {
            Section("Main menu") {
                ForEach(viewModel.items) {  item in
                    Button(item.title, action: {
                        viewModel.tap(item: item)
                    })
                }
            }
            Section("App information") {
                HStack {
                    Text("App version")
                    Spacer()
                    Text(viewModel.appVersion)
                }
            }
        }
        .navigationTitle(viewModel.title)
    }
}
