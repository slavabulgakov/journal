import SwiftUI

struct DataExtractorView: View {
    @ObservedObject var viewModel: DataExtractorViewModel

    var body: some View {
        VStack {
            if viewModel.isClipboardButtonShown {
                Button("Paste from clipboard", action: viewModel.pasteFromClipboard)
            }
            TextEditor(text: $viewModel.fullText)
        }
    }
}
