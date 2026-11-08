import SwiftUI

extension View {
    func notesSearchable<Config: SearchNotesConfig>(config: Config, contextProvider: ContextProvider, onNoteTap: @escaping (Note) -> Void) -> some View {
        modifier(SearchNotesModifier(config: config, contextProvider: contextProvider, onNoteTap: onNoteTap))
    }

    func notesSearchable<Config: SearchNotesConfig>(config: Config, contextProvider: ContextProvider, isPresented: Binding<Bool>, onNoteTap: @escaping (Note) -> Void) -> some View {
        modifier(PresentableSearchNotesModifier(config: config, contextProvider: contextProvider, isPresented: isPresented, onNoteTap: onNoteTap))
    }
}

private struct PresentableSearchNotesModifier<Config: SearchNotesConfig>: ViewModifier {
    @Binding private var isPresented: Bool
    private var onNoteTap: (Note) -> Void
    @StateObject private var viewModel: SearchNotesModifierModel<Config>

    init(config: Config, contextProvider: ContextProvider, isPresented: Binding<Bool>, onNoteTap: @escaping (Note) -> Void) {
        self.onNoteTap = onNoteTap
        _viewModel = StateObject(wrappedValue: SearchNotesModifierModel(config: config, contextProvider: contextProvider))
        _isPresented = isPresented
    }

    func body(content: Content) -> some View {
        content
            .modifier(UnderlyingSearchNotesModifier(viewModel: viewModel, onNoteTap: onNoteTap))
            .backports
            .searchable(text: $viewModel.searchText, isPresented: $isPresented)
    }
}

private struct SearchNotesModifier<Config: SearchNotesConfig>: ViewModifier {
    private var onNoteTap: (Note) -> Void
    @StateObject private var viewModel: SearchNotesModifierModel<Config>

    init(config: Config, contextProvider: ContextProvider, onNoteTap: @escaping (Note) -> Void) {
        self.onNoteTap = onNoteTap
        _viewModel = StateObject(wrappedValue: SearchNotesModifierModel(config: config, contextProvider: contextProvider))
    }

    func body(content: Content) -> some View {
        content
            .modifier(UnderlyingSearchNotesModifier(viewModel: viewModel, onNoteTap: onNoteTap))
            .searchable(text: $viewModel.searchText)
    }
}

private struct UnderlyingSearchNotesModifier<Config: SearchNotesConfig>: ViewModifier {
    @ObservedObject var viewModel: SearchNotesModifierModel<Config>
    var onNoteTap: (Note) -> Void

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
                                onNoteTap(note)
                            }) {
                                NoteRowView(
                                    title: note.title,
                                    subtitle: viewModel.subtitle(for: note),
                                    folder: viewModel.folderTitle(for: note)
                                )
                            }
                        }
                    }
                }
                .modifier(EmptyListOverlayModifier(isEmpty: viewModel.isEmpty))
                .environment(
                    \.emptyListOverlayContent,
                     EmptyListOverlayContent(
                        title: "No results for \"\(viewModel.searchText)\"",
                        description: "Check your spelling or try a new search.",
                        systemImage: "magnifyingglass"
                     )
                )
            }
        }
        .alert(error: $viewModel.error) {}
    }
}
