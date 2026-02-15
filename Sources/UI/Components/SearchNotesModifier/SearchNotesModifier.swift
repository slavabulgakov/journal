import SwiftUI

extension View {
    func notesSearchable<Factory: SearchNotesFetchRequestFactory>(factory: Factory, contextProvider: ContextProvider, onTapNote: @escaping (Note) -> Void) -> some View {
        self.modifier(SearchNotesModifier(factory: factory, contextProvider: contextProvider, onTapNote: onTapNote))
    }

    func notesSearchable<Factory: SearchNotesFetchRequestFactory>(factory: Factory, contextProvider: ContextProvider, isPresented: Binding<Bool>, onTapNote: @escaping (Note) -> Void) -> some View {
        self.modifier(PresentableSearchNotesModifier(factory: factory, contextProvider: contextProvider, isPresented: isPresented, onTapNote: onTapNote))
    }
}

private struct PresentableSearchNotesModifier<Factory: SearchNotesFetchRequestFactory>: ViewModifier {
    @Binding private var isPresented: Bool
    private var onTapNote: (Note) -> Void
    @StateObject private var viewModel: SearchNotesModifierModel<Factory>

    init(factory: Factory, contextProvider: ContextProvider, isPresented: Binding<Bool>, onTapNote: @escaping (Note) -> Void) {
        self.onTapNote = onTapNote
        _viewModel = StateObject(wrappedValue: SearchNotesModifierModel(factory: factory, contextProvider: contextProvider))
        _isPresented = isPresented
    }

    func body(content: Content) -> some View {
        content
            .modifier(UnderlyingSearchNotesModifier(viewModel: viewModel, onTapNote: onTapNote))
            .modifier(Searchable(isPresented: $isPresented, searchText: $viewModel.searchText))
    }
}

private struct SearchNotesModifier<Factory: SearchNotesFetchRequestFactory>: ViewModifier {
    private var onTapNote: (Note) -> Void
    @StateObject private var viewModel: SearchNotesModifierModel<Factory>

    init(factory: Factory, contextProvider: ContextProvider, onTapNote: @escaping (Note) -> Void) {
        self.onTapNote = onTapNote
        _viewModel = StateObject(wrappedValue: SearchNotesModifierModel(factory: factory, contextProvider: contextProvider))
    }

    func body(content: Content) -> some View {
        content
            .modifier(UnderlyingSearchNotesModifier(viewModel: viewModel, onTapNote: onTapNote))
            .searchable(text: $viewModel.searchText)
    }
}

private struct UnderlyingSearchNotesModifier<Factory: SearchNotesFetchRequestFactory>: ViewModifier {
    @ObservedObject var viewModel: SearchNotesModifierModel<Factory>
    var onTapNote: (Note) -> Void

    func body(content: Content) -> some View {
        Group {
            if viewModel.searchText.isEmpty {
                content
            } else if viewModel.isSearching {
                ProgressView("Searching...")
                    .controlSize(.large)
            } else {
                List {
                    Section(header: Text(viewModel.headerText)) {
                        ForEach(viewModel.notes, id: \.objectID) { note in
                            Button(action: {
                                onTapNote(note)
                            }) {
                                VStack(alignment: .leading) {
                                    Text(note.title)
                                    Text(viewModel.subtitle(for: note))
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .errorAlert(error: $viewModel.error)
    }
}

@available(iOS, deprecated: 17, message: "Remove Searchable modifier when targeting iOS 17 or later")
private struct Searchable: ViewModifier {
    var isPresented: Binding<Bool>
    var searchText: Binding<String>

    func body(content: Content) -> some View {
        if #available(iOS 17, *) {
            content.searchable(text: searchText, isPresented: isPresented)
        } else {
            content.searchable(text: searchText)
        }
    }
}
