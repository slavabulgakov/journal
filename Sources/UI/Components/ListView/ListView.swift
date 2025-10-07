import SwiftUI
import CoreData

struct ListView<ViewModel: ListViewModel, ItemView: ListItemView>: View where ViewModel.Model == ItemView.Item {
    typealias Item = ViewModel.Model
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
        UnderlyingList<Item, ItemView>(
            items: FetchRequest(fetchRequest: fetchRequest),
            shouldShowLoadingCell: shouldShowLoadingCell,
            headers: viewModel.headers,
            swipeAction: viewModel.swipeAction,
            onLoadingCellAppear: loadAllItems,
            onTap: viewModel.tap,
            onDelete: viewModel.delete,
            onItemsCountUpdated: updateItemsCount
        )
        .environment(\.managedObjectContext, viewModel.viewContext)
        .navigationTitle(viewModel.title)
        .errorAlert(error: $viewModel.error)
    }

    private func loadAllItems() {
        fetchLimit = 0
    }

    private func updateItemsCount(_ count: Int) {
        if fetchLimit > 0 {
            hasFetchLimitReached = count >= fetchLimit
        }
    }

    func withAddToolbarButton(onTap: @escaping () -> Void) -> some View {
        withToolbarButton(title: "Add", onTap: onTap)
    }

    func withToolbarButton(title: String, onTap: @escaping () -> Void) -> some View {
        toolbar(content: {
            Button(title, action: onTap)
        })
    }
}

private struct UnderlyingList<Item: NSManagedObject, ItemView: ListItemView>: View where ItemView.Item == Item {
    @FetchRequest var items: FetchedResults<Item>
    let shouldShowLoadingCell: Bool
    let headers: [ListViewHeader]
    let swipeAction: ListViewSwipeAction<Item>
    let onLoadingCellAppear: () -> Void
    let onTap: (Item) -> Void
    let onDelete: (Item) -> Void
    let onItemsCountUpdated: (Int) -> Void

    var body: some View {
        List {
            ForEach(headers, id: \.title) { header in
                Button(action: { header.onTap() }, label: {
                    Label(header.title, systemImage: header.systemImage)
                })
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
        }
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
        case .action(let title, let systemImage, let action):
            makeDeleteActionButton(item: item)
            Button(action: {
                action(item)
            }, label: {
                Label(title, systemImage: systemImage)
            })
        }
    }

    private func makeDeleteActionButton(item: Item) -> some View {
        Button(role: .destructive, action: {
            onDelete(item)
        }, label: { Label("delete", systemImage: "trash") })
    }
}

protocol ListItemView: View {
    associatedtype Item

    init(_ item: Item)
}
