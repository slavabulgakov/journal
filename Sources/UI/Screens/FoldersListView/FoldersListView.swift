import SwiftUI

struct FoldersListView: View {
    @ObservedObject var viewModel: FoldersListViewModel
    var buttons: Buttons

    var body: some View {
        ListView<FoldersListViewModel, FolderListItemView>(viewModel: viewModel)
            .toolbar(content: {
                ToolbarItem(placement: .navigationBarLeading) {
                    if buttons.contains(.back) {
                        Button(action: viewModel.dismiss) {
                            HStack(spacing: 5) {
                                Image(systemName: "chevron.backward")
                                Text("Back")
                            }
                        }
                    }
                }
                ToolbarItem(placement: .automatic) {
                    if buttons.contains(.add) {
                        Button("Add", action: viewModel.add)
                    }
                }
                ToolbarItem(placement: .automatic) {
                    if buttons.contains(.cancel) {
                        Button("Cancel", action: viewModel.dismiss)
                    }
                }
            })
    }

    struct Buttons: OptionSet {
        let rawValue: Int

        static let cancel = Buttons(rawValue: 1 << 0)
        static let add = Buttons(rawValue: 1 << 1)
        static let back = Buttons(rawValue: 1 << 2)
    }
}
