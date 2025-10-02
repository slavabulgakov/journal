import SwiftUI

struct FolderPickerView: View {
    @ObservedObject var viewModel: FolderPickerViewModel

    var body: some View {
        ListView<FolderPickerViewModel, FolderListItemView>(viewModel: viewModel)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel", action: viewModel.dismiss)
                }
            })
    }
}
