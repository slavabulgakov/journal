import SwiftUI

struct NotesListView: View {
    @ObservedObject var viewModel: NotesListViewModel
    var buttons: Buttons

    var body: some View {
        VStack {
            ListView<NotesListViewModel, NoteListItemView>(viewModel: viewModel)
                .toolbar(content: {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        if buttons.contains(.add) {
                            Button("Add", action: viewModel.add)
                        }
                        if buttons.contains(.cancel) {
                            Button("Cancel", action: viewModel.cancel)
                        }
                    }
                })
            if buttons.contains(.bottomAdd) {
                Button("Add", action: viewModel.add)
            }
        }
    }

    struct Buttons: OptionSet {
        let rawValue: Int

        static let cancel = Buttons(rawValue: 1 << 0)
        static let add = Buttons(rawValue: 1 << 1)
        static let bottomAdd = Buttons(rawValue: 1 << 2)
    }
}
