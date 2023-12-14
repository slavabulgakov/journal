import SwiftUI

struct DebugDuplicationListItemView: View {
    @ObservedObject var item: DebugCustomFieldsListItem

    init(item: DebugCustomFieldsListItem) {
        self.item = item
    }

    var body: some View {
        Text(item.title)
    }
}
