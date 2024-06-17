import SwiftUI

struct SearchView: View {
    @ObservedObject var viewModel: SearchViewModel

    var body: some View {
        List(viewModel.sections, rowContent: { section in
            Section(section.title) {
                ForEach(section.items) { item in
                    SearchListItemView(item: item)
                }
            }
        })
        .onAppear(perform: viewModel.fetch)
        .errorAlert(error: $viewModel.error)
    }
}
