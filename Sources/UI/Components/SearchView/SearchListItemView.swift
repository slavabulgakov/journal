import SwiftUI

struct SearchListItemView: View {
    private let item: SearchViewModel.SearchListItem

    init(item: SearchViewModel.SearchListItem) {
        self.item = item
    }

    var body: some View {
        Button(action: item.tap, label: {
            VStack(alignment: .leading) {
                Text(item.title)
                if let foundFragment = item.foundFragment {
                    Text(foundFragment)
                }
                if let folderName = item.folderName {
                    HStack {
                        Image(systemName: "folder")
                        Text(folderName)
                    }
                }
            }
        })
    }
}
