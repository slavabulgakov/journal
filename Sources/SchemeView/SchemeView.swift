import SwiftUI

struct SchemeView: View {
    @ObservedObject var viewModel: SchemeViewModel

    var body: some View {
        VStack {
            Button("Save", action: viewModel.save)
            TextField("title", text: $viewModel.title)
            TextField("url", text: $viewModel.url)
        }.navigationTitle("SchemeView")
    }
}
