#if DEBUG
import SwiftUI

struct DebugDuplicationListItemView: View {
    @ObservedObject var item: DebugDuplicationViewModel.DebugActionLinksListItem

    init(item: DebugDuplicationViewModel.DebugActionLinksListItem) {
        self.item = item
    }

    var body: some View {
        Text(item.title)
    }
}
#endif
