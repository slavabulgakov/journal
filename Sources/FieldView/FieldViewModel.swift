import SwiftUI
import CoreData

final class FieldViewModel: BaseViewModel, Identifiable {
    let context: NSManagedObjectContext
    var id: UUID
    var title: String
    var kind: KindFull
    var value: String
    var actions: [Action] {
        var actions = [Action]()
        switch kind {
        case .text, .number:
            break
        case .scheme(let customFieldEntity):
            actions.append(contentsOf: customFieldEntity.schemes?.compactMap({ $0 as? SchemeEntity }).enumerated().map(URLSchemeAction.init) ?? [])
        case .undefined:
            return []
        }
        actions.append(CopyAction(id: actions.count))
        return actions
    }
    var color: Color {
        switch kind {
        case .text, .number, .scheme:
            return .blue
        case .undefined:
            return .red
        }
    }

    init(field: FieldDTO, context: NSManagedObjectContext) {
        self.id = field.id
        self.title = field.title
        self.kind = KindFull(field.kind, context: context)
        self.value = field.value
        self.context = context
    }

    init(id: UUID, title: String, kind: KindFull, value: String, context: NSManagedObjectContext) {
        self.id = id
        self.title = title
        self.kind = kind
        self.value = value
        self.context = context
    }

    func fetch() -> [KindFull] {
        run {
            let fetchRequest = CustomFieldEntity.fetchRequest()
            let entity = try context.fetch(fetchRequest)
            return [.text, .number] + entity.map(KindFull.scheme)
        } ?? []
    }
}
