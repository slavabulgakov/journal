import SwiftUI

struct CustomFieldDefinitionListItemView: ListItemView {
    let name: String
    let subtitle: LocalizedStringResource
    let edited: String

    init(_ customFieldDefinition: CustomFieldDefinition) {
        name = customFieldDefinition.name
        let regexesSubstring = LocalizedStringResource("\(customFieldDefinition.regexes.count) regular expressions")
        subtitle = "\(customFieldDefinition.actions.count) actions, \(regexesSubstring)"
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
            RowChevronRight()
        }
    }
}
