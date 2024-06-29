import SwiftUI

struct RegexView: View {
    @ObservedObject var viewModel: RegexViewModel

    var body: some View {
        List {
            TextInput("Regex", text: $viewModel.regex)
        }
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
