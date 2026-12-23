import SwiftUI

extension NoteView {
    struct ViewNoteView: View {
        @ObservedObject var viewModel: NoteViewModel.ViewNoteViewModel

        var body: some View {
            ScrollViewReader { proxy in
                List {
                    Section(
                        content: {
                            ForEach(viewModel.fields, content: { fieldItem in
                                switch fieldItem {
                                case .location(let vm):
                                    LocationFieldView(viewModel: vm)
                                case .regular(let vm):
                                    FieldView(viewModel: vm)
                                }
                            })
                        },
                        footer: {
                            Text(viewModel.datesText)
                        }
                    )
                }
                .onAppear {
                    viewModel.loadFields()
                }
                .alert(error: $viewModel.error) {}
                .onChange(of: viewModel.scrollFieldID) { scrollFieldID in
                    if let scrollFieldID {
                        withAnimation {
                            proxy.scrollTo(scrollFieldID, anchor: .bottom)
                        }
                    }
                }
            }
        }
    }
}
