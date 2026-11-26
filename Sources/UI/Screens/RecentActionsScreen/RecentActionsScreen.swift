import SwiftUI
import RevenueCatUI
import CoreData

struct RecentActionsScreen: View {
    @ObservedObject var viewModel: RecentActionsViewModel
    @ObservedObject var syncMonitor: SyncMonitor
    @ObservedObject var premiumSubscriptionManager: PremiumSubscriptionManager
    @State private var displayHelp = false

    var body: some View {
        RecentActionsList(
            viewModel: viewModel,
            actions: FetchRequest(fetchRequest: RecentAction.makeRecentFetchRequest())
        )
        .environment(\.managedObjectContext, viewModel.viewContext)
        .emptyListOverlayContent(
            title: "No Recent Actions",
            description: "Actions you run will appear here.",
            systemImage: "clock.fill"
        )
        .navigationTitle("Actions", isSyncing: syncMonitor.isInProgress)
        .alert(error: $viewModel.error) {}
        .onAppear(perform: viewModel.trackSeenEvent)
        .toolbar(content: {
            ToolbarItem(placement: .topBarTrailing) {
                HelpButton(displayHelp: $displayHelp)
            }
            if !premiumSubscriptionManager.hasPremiumSubscription {
                ToolbarItem(placement: .topBarTrailing) {
                    PremiumSubscriptionToolbarButton()
                }
            }
        })
        .sheet(isPresented: $displayHelp) {
            HelpScreen()
        }
        .environment(\.helpTag, .actions)
    }
}

struct RecentActionsList: View {
    var viewModel: RecentActionsViewModel
    @FetchRequest var actions: FetchedResults<RecentAction>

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
        .modifier(EmptyListOverlayModifier(isEmpty: actions.isEmpty))
    }
}
