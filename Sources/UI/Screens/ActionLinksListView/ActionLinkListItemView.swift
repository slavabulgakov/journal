import SwiftUI

struct ActionLinkListItemView: ListItemView {
    let name: String

    init(_ actionLink: CustomFieldDefinition) {
        name = actionLink.name
    }

    var body: some View {
        Text(name)
    }
}
