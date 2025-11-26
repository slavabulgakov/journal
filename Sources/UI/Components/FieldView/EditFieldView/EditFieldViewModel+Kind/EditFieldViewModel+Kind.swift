import CoreData
import SwiftUI

extension EditFieldViewModel {
    enum Kind {
        case text(InputValueViewModel)
        case number(InputValueViewModel)
        case note(InputValueViewModel)
        case actionLink(ActionLinkValue)
        case attachment(AttachmentViewModel)
        case unsupported
    }
}
