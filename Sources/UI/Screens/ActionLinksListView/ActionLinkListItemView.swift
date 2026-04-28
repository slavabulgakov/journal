import SwiftUI

struct ActionLinkListItemView: ListItemView {
    let name: String

    init(_ customFieldDefinition: CustomFieldDefinition) {
        name = customFieldDefinition.name
    }

    var body: some View {
        Text(name)
    }
}
