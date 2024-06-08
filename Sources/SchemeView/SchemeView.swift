import SwiftUI

struct SchemeView: View, TitleView {
    @ObservedObject var viewModel: SchemeViewModel
    var title: String { viewModel.title }

    var body: some View {
        VStack {
            List {
                TextInput("Title", text: $viewModel.title)
                TextInput("Url", text: $viewModel.url)
            }
        }
        .navigationTitle("SchemeView")
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save", action: { viewModel.save() })
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: { viewModel.cancel() })
            }
        })
    }
}
