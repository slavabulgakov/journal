import SwiftUI
import CoreData

struct NotesListView: View {
    @ObservedObject var viewModel: NotesListViewModel

    var body: some View {
        UnderlyingList(
            notes: FetchRequest(fetchRequest: viewModel.fetchRequest),
            shouldShowLoadingCell: viewModel.shouldShowLoadingCell,
            onLoadingCellAppear: viewModel.loadAllNotes,
            onTap: viewModel.tap,
            onDelete: viewModel.delete,
            onNotesCountUpdated: viewModel.updateNotesCount
        )
        .environment(\.managedObjectContext, viewModel.context)
        .navigationTitle(viewModel.title)
        .toolbar(content: {
            Button("Add", action: viewModel.add)
        })
    }
}

private struct UnderlyingList: View {
    @FetchRequest var notes: FetchedResults<Note>
    let shouldShowLoadingCell: Bool
    let onLoadingCellAppear: () -> Void
    let onTap: (Note) -> Void
    let onDelete: (Note) -> Void
    let onNotesCountUpdated: (Int) -> Void

    var body: some View {
        List {
            ForEach(notes, id: \.objectID) { note in
                Button(note.title, action: { onTap(note) })
            }
            .onDelete(perform: { indexes in
                for index in indexes {
                    let note = notes[index]
                    onDelete(note)
                }
            })
            if shouldShowLoadingCell {
                ProgressView().task {
                    do {
                        try await Task.sleep(nanoseconds: NSEC_PER_SEC / 4)
                    } catch {
                        return
                    }
                    onLoadingCellAppear()
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
        }
        .onAppear {
            onNotesCountUpdated(notes.count)
        }
    }
}
