import SwiftUI

struct SchemeView: View {
    @ObservedObject var viewModel: SchemeViewModel

    var body: some View {
        VStack {
            List {
                TextField("title", text: $viewModel.title)
                TextField("url", text: $viewModel.url)
            }
        }
        .navigationTitle("SchemeView")
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save", action: viewModel.save)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: viewModel.cancel)
            }
        })
    }
}
