import SwiftUI

struct SearchNotesModifier<Factory: SearchNotesFetchRequestFactory>: ViewModifier {
    @StateObject private var viewModel: SearchNotesModifierModel<Factory>

    init(factory: Factory, contextProvider: ContextProvider) {
        _viewModel = StateObject(wrappedValue: SearchNotesModifierModel(factory: factory, contextProvider: contextProvider))
    }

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
                            VStack(alignment: .leading) {
                                Text(note.title)
                                Text(viewModel.subtitle(for: note))
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .searchable(text: $viewModel.searchText)
        .errorAlert(error: $viewModel.error)
    }
}
