import SwiftUI

struct ActionLinkListItemView: ListItemView {
    let title: String

    init(_ actionLink: ActionLink) {
        title = actionLink.title
    }

    var body: some View {
        Text(title)
    }
}
