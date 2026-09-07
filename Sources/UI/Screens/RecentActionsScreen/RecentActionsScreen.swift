import SwiftUI
import RevenueCatUI

struct RecentActionsScreen: View {
    @ObservedObject var viewModel: RecentActionsViewModel
    @ObservedObject var syncMonitor: SyncMonitor
    @ObservedObject var premiumSubscriptionManager: PremiumSubscriptionManager
    @State private var displayPaywall = false

    var body: some View {
        RecentActionsList(
            viewModel: viewModel,
            actions: FetchRequest(fetchRequest: RecentAction.makeRecentFetchRequest())
        )
        .environment(\.managedObjectContext, viewModel.viewContext)
        .navigationTitle("Actions", isSyncing: syncMonitor.isInProgress)
        .errorAlert(error: $viewModel.error)
        .onAppear(perform: viewModel.trackSeenEvent)
        .toolbar(content: {
            if !premiumSubscriptionManager.hasPremiumSubscription {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Pro", action: {
                        displayPaywall.toggle()
                    })
                    .sheet(isPresented: $displayPaywall) {
                        PaywallView()
                    }
                }
            }
        })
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
    }
}
