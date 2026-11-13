import SwiftUI
import CoreData

struct ListView<ItemView: ListItemView>: View where ItemView.Item: NSManagedObject {
    typealias Item = ItemView.Item
    @State private var fetchLimit = 1000
    @State private var hasFetchLimitReached = false
    var makeFetchRequest: () -> NSFetchRequest<Item>
    var header: LocalizedStringKey? = nil
    var headerItems: [ListViewSupplementaryItem]
    var footerItems: [ListViewSupplementaryItem]
    var swipeAction: ListViewSwipeAction<Item>
    var onTap: (Item) -> Void
    var onDelete: (Item) -> Void
    var viewContext: NSManagedObjectContext

    private var shouldShowLoadingCell: Bool {
        fetchLimit > 0 && hasFetchLimitReached
    }

    private var fetchRequest: NSFetchRequest<Item> {
        let request = makeFetchRequest()
        request.includesPropertyValues = false
        request.fetchLimit = fetchLimit
        return request
    }

    var body: some View {
        UnderlyingList<Item, ItemView>(
            items: FetchRequest(fetchRequest: fetchRequest),
            shouldShowLoadingCell: shouldShowLoadingCell,
            header: header,
            headerItems: headerItems,
            footerItems: footerItems,
            swipeAction: swipeAction,
            onLoadingCellAppear: loadAllItems,
            onTap: onTap,
            onDelete: onDelete,
            onItemsCountUpdated: updateItemsCount
        )
        .environment(\.managedObjectContext, viewContext)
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

private struct UnderlyingList<Item: NSManagedObject, ItemView: ListItemView>: View where ItemView.Item == Item {
    @FetchRequest var items: FetchedResults<Item>
    let shouldShowLoadingCell: Bool
    let header: LocalizedStringKey?
    let headerItems: [ListViewSupplementaryItem]
    let footerItems: [ListViewSupplementaryItem]
    let swipeAction: ListViewSwipeAction<Item>
    let onLoadingCellAppear: () -> Void
    let onTap: (Item) -> Void
    let onDelete: (Item) -> Void
    let onItemsCountUpdated: (Int) -> Void

    var body: some View {
        List {
            Section {
                ForEach(headerItems, id: \.id) { header in
                    if let color = header.color {
                        Button(action: { header.onTap() }, label: {
                            Label(header.title, systemImage: header.systemImage)
                        })
                        .foregroundStyle(color)
                    } else {
                        Button(action: { header.onTap() }, label: {
                            Label(header.title, systemImage: header.systemImage)
                        })
                    }
                }
                ForEach(items, id: \.objectID) { item in
                    Button(action: { onTap(item) }, label: { ItemView(item) })
                        .swipeActions(content: { makeSwipeActions(item: item) })
                }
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
                ForEach(footerItems, id: \.id) { item in
                    Button(action: { item.onTap() }, label: {
                        Label(item.title, systemImage: item.systemImage)
                    })
                }
            } header: {
                if let header {
                    Text(header)
                }
            }
        }
        .modifier(EmptyListOverlayModifier(isEmpty: headerItems.isEmpty && footerItems.isEmpty && items.isEmpty))
        .environment(\.defaultMinListHeaderHeight, 0)
        .onAppear {
            onItemsCountUpdated(items.count)
        }
    }

    @ViewBuilder
    private func makeSwipeActions(item: Item) -> some View {
        switch swipeAction {
        case .none:
            EmptyView()
        case .onlyDelete:
            makeDeleteActionButton(item: item)
        case .action(let title, let tintColor, let systemImage, let action):
            makeDeleteActionButton(item: item)
            Button(action: {
                action(item)
            }, label: {
                Label(title, systemImage: systemImage)
            })
            .tint(tintColor)
        }
    }

    private func makeDeleteActionButton(item: Item) -> some View {
        Button(action: {
            onDelete(item)
        }, label: {
            Label("Delete", systemImage: "trash")
        })
        .tint(.red)
    }
}

protocol ListItemView: View {
    associatedtype Item

    init(_ item: Item)
}
