import CoreData
import SwiftUI

extension EditFieldViewModel {
    enum Kind {
        case text(InputValueViewModel)
        case phoneNumber(InputValueViewModel)
        case customFieldDefinition(CustomFieldDefinitionValue)
        case attachment(AttachmentViewModel)
        case location(lat: InputValueViewModel, lon: InputValueViewModel)
        case unsupported
    }
}
