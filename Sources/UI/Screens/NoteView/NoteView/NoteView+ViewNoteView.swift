import SwiftUI

extension NoteView {
    struct ViewNoteView: View {
        @ObservedObject var viewModel: NoteViewModel.ViewNoteViewModel

        var body: some View {
            ScrollViewReader { proxy in
                List {
                    Section(
                        content: {
                            ForEach(viewModel.fields, content: { fieldViewModel in
                                if fieldViewModel.shouldShowMap {
                                    FieldMapView(viewModel: fieldViewModel)
                                } else {
                                    FieldView(viewModel: fieldViewModel)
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
