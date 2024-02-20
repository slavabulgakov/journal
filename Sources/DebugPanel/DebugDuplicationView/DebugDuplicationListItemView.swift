import SwiftUI

struct DebugDuplicationListItemView: View {
    @ObservedObject var item: DebugActionLinksListItem

    init(item: DebugActionLinksListItem) {
        self.item = item
    }

    var body: some View {
        Text(item.title)
    }
}
