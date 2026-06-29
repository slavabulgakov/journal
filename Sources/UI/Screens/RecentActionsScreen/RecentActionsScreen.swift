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
    var viewModel: RecentActionsViewModel
    @FetchRequest var actions: FetchedResults<ActionEntry>

    var body: some View {
        List {
            Section {
                ForEach(RecentActionsListItem.makeItems(actions: actions)) { item in
                    RecentActionRow(
                        item: item,
                        onTap: { viewModel.execute(item.action) },
                        onInfoTap: { viewModel.openNote(for: item.action) }
                    )
                    .swipeActions {
                        Button("Delete", role: .destructive) {
                            viewModel.delete(item.actions)
                        }
                    }
                }
            }
        }
    }
}
