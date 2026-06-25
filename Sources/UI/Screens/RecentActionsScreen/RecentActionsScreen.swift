import SwiftUI

struct RecentActionsScreen: View {
    @ObservedObject var viewModel: RecentActionsViewModel

    var body: some View {
        RecentActionsList(
            viewModel: viewModel,
            actions: FetchRequest(fetchRequest: ActionEntry.makeRecentFetchRequest())
        )
        .environment(\.managedObjectContext, viewModel.viewContext)
        .navigationTitle("Recent actions")
        .errorAlert(error: $viewModel.error)
    }
}

struct RecentActionsList: View {
    @ObservedObject var viewModel: RecentActionsViewModel
    @FetchRequest var actions: FetchedResults<ActionEntry>

    var body: some View {
        List {
            Section {
                ForEach(actions, id: \.objectID) { action in
                    RecentActionRow(action: action, onTap: { viewModel.execute(action) }, onInfoTap: { viewModel.openNote(for: action) })
                        .swipeActions {
                            Button("Delete", role: .destructive) {
                                viewModel.delete(action)
                            }
                        }
                }
            }
        }
    }
}
