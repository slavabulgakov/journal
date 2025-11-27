import SwiftUI

struct ActionLinkListItemView: ListItemView {
    let name: String

    init(_ actionLink: ActionLink) {
        name = actionLink.name
    }

    var body: some View {
        Text(name)
    }
}
