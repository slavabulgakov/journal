import SwiftUI
import CoreData

struct ListView<ViewModel: ListViewModel, Item: ListItem>: View where ViewModel.Model == Item {
    @ObservedObject var viewModel: ViewModel
    @State private var fetchLimit = 1000
    @State private var hasFetchLimitReached = false

    private var shouldShowLoadingCell: Bool {
        fetchLimit > 0 && hasFetchLimitReached
    }

    private var fetchRequest: NSFetchRequest<Item> {
        let request = viewModel.makeFetchRequest()
        request.includesPropertyValues = false
        request.fetchLimit = fetchLimit
        return request
    }

    var body: some View {
        UnderlyingList(
            items: FetchRequest(fetchRequest: fetchRequest),
            shouldShowLoadingCell: shouldShowLoadingCell,
            header: viewModel.header,
            swipeAction: viewModel.swipeAction,
            onLoadingCellAppear: loadAllItems,
            onTap: viewModel.tap,
            onDelete: viewModel.delete,
            onItemsCountUpdated: updateItemsCount,
            systemImage: viewModel.systemImage
        )
        .environment(\.managedObjectContext, viewModel.context)
        .navigationTitle(viewModel.title)
        .toolbar(content: {
            Button("Add", action: viewModel.add)
        })
    }

    private func loadAllItems() {
        fetchLimit = 0
    }

    private func updateItemsCount(_ count: Int) {
        if fetchLimit > 0 {
            hasFetchLimitReached = count >= fetchLimit
        }
    }
}

private struct UnderlyingList<Item: ListItem>: View {
    @FetchRequest var items: FetchedResults<Item>
    let shouldShowLoadingCell: Bool
    let header: ListViewHeader?
    let swipeAction: ListViewSwipeAction<Item>?
    let onLoadingCellAppear: () -> Void
    let onTap: (Item) -> Void
    let onDelete: (Item) -> Void
    let onItemsCountUpdated: (Int) -> Void
    let systemImage: String?

    var body: some View {
        List {
            if let header {
                ListItemView(title: header.title, onTap: header.onTap, systemImage: systemImage)
            }
            ForEach(items, id: \.objectID) { item in
                ListItemView(title: item.title, onTap: { onTap(item) }, systemImage: systemImage)
                    .swipeActions(content: { swipeActions(item: item) })
            }
            .onDelete(perform: { indexes in
                for index in indexes {
                    let item = items[index]
                    onDelete(item)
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
            onItemsCountUpdated(items.count)
        }
    }

    @ViewBuilder
    private func swipeActions(item: Item) -> some View {
        Button(role: .destructive, action: {
            onDelete(item)
        }, label: { Label("delete", systemImage: "trash") })
        if let swipeAction {
            Button(action: {
                swipeAction.action(item)
            }, label: { Label(swipeAction.title, systemImage: swipeAction.systemImage) }).tint(.orange)
        }
    }

    struct ListItemView: View {
        let title: String
        let onTap: () -> Void
        let systemImage: String?

        var body: some View {
            if let systemImage {
                Button(action: { onTap() }, label: { Label(title, systemImage: systemImage)})
            } else {
                Button(title, action: { onTap() })
            }
        }
    }
}

protocol ListItem: NSManagedObject {
    var title: String { get }
}
