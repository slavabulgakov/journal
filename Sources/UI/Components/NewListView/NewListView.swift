import SwiftUI
import CoreData

struct NewListView<ViewModel: NewListViewModel, ListItem: NewListItem>: View where ViewModel.Model == ListItem {
    @ObservedObject var viewModel: ViewModel

    var body: some View {
        UnderlyingList(
            items: FetchRequest(fetchRequest: viewModel.fetchRequest),
            shouldShowLoadingCell: viewModel.shouldShowLoadingCell,
            header: viewModel.header,
            onLoadingCellAppear: viewModel.loadAll,
            onTap: viewModel.tap,
            onDelete: viewModel.delete,
            onItemsCountUpdated: viewModel.updateItemsCount
        )
        .environment(\.managedObjectContext, viewModel.context)
        .navigationTitle(viewModel.title)
        .toolbar(content: {
            Button("Add", action: viewModel.add)
        })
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
