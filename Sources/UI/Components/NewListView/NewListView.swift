import SwiftUI
import CoreData

struct NewListView<ViewModel: NewListViewModel, ListItem: NewListItem>: View where ViewModel.Model == ListItem {
    @ObservedObject var viewModel: ViewModel
    @State private var fetchLimit = 1000
    @State private var hasFetchLimitReached = false

    private var shouldShowLoadingCell: Bool {
        fetchLimit > 0 && hasFetchLimitReached
    }

    private var fetchRequest: NSFetchRequest<ListItem> {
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
            onLoadingCellAppear: loadAllItems,
            onTap: viewModel.tap,
            onDelete: viewModel.delete,
            onItemsCountUpdated: updateItemsCount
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

private struct UnderlyingList<Item: NewListItem>: View {
    @FetchRequest var items: FetchedResults<Item>
    let shouldShowLoadingCell: Bool
    let header: NewListViewHeader?
    let onLoadingCellAppear: () -> Void
    let onTap: (Item) -> Void
    let onDelete: (Item) -> Void
    let onItemsCountUpdated: (Int) -> Void

    var body: some View {
        List {
            if let header {
                Button(header.title, action: header.onTap)
            }
            ForEach(items, id: \.objectID) { item in
                Button(item.title, action: { onTap(item) })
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
}

protocol NewListItem: NSManagedObject {
    var title: String { get }
}
