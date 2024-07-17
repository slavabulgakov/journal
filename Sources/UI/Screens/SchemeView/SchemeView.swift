import SwiftUI

struct SchemeView: View {
    @ObservedObject var viewModel: SchemeViewModel

    var body: some View {
        VStack {
            List {
                TextInput("Title", text: $viewModel.title)
                TextInput("URL pattern", text: $viewModel.urlPattern)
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
