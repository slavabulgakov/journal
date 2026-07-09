import SwiftUI

struct CustomFieldDefinitionListItemView: ListItemView {
    let name: String
    let subtitle: String
    let edited: String

    init(_ customFieldDefinition: CustomFieldDefinition) {
        name = customFieldDefinition.name
        subtitle = "\(customFieldDefinition.actions.count) actions, \(customFieldDefinition.regexes.count) regular expressions"
        edited = customFieldDefinition.edited.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().hour().minute(.twoDigits))
    }

    var body: some View {
        HStack {
            ThreeLinesRowBlock(
                title: name,
                subtitle: subtitle,
                detail: edited
            )
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(Color(.secondaryLabel))
        }
    }
}
