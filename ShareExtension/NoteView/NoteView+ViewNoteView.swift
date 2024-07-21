import SwiftUI

extension NoteView {
    struct ViewNoteView: View {
        var viewModel: NoteViewModel.ViewNoteViewModel

        var body: some View {
            EmptyView()
                .onAppear(perform: {
                    log(log: "ViewNoteView shouldn't be shown in share extension.", type: .error)
                })
        }
    }
}
