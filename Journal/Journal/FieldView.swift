import SwiftUI
import CoreData

struct FieldView: View {
    @ObservedObject var viewModel: FieldViewModel
    @State private var showingOptions = false

    var body: some View {
        HStack {
            TextField("title", text: $viewModel.title)
            Button(viewModel.kind.description) {
                showingOptions = true
            }.confirmationDialog("Select", isPresented: $showingOptions) {
                ForEach(viewModel.fetch(), id: \.self) { kind in
                    Button(kind.description) {
                        viewModel.kind = kind
                    }
                }
            }
            TextField("value", text: $viewModel.value)
        }
    }
}

final class FieldDTO: Identifiable, ObservableObject, Codable {
    var id: UUID
    var title: String
    var kind: Kind
    var value: String

    init(id: UUID, title: String, kind: Kind, value: String) {
        self.id = id
        self.title = title
        self.kind = kind
        self.value = value
    }

    init(_ field: FieldViewModel) {
        id = field.id
        title = field.title
        kind = Kind(kind: field.kind)
        value = field.value
    }
}

enum Kind: CustomStringConvertible, Codable {
    case text
    case number
    case scheme(String)

    var description: String {
        switch self {
        case .text: return "text"
        case .number: return "number"
            case .scheme(let name): return "scheme(\(name))"
        }
    }

    init(kind: KindFull) {
        switch kind {
        case .text: self = .text
        case .number: self = .number
        case .scheme(let entity): self = .scheme(entity.name!)
        }
    }
}

enum KindFull: CustomStringConvertible, Hashable {
    case text
    case number
    case scheme(CustomFieldEntity)

    init(_ kind: Kind, context: NSManagedObjectContext) {
        switch kind {
        case .text: self = .text
        case .number: self = .number
        case .scheme(let name):
            let fetchRequest = NSFetchRequest<CustomFieldEntity>(entityName: "CustomFieldEntity")
            fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(CustomFieldEntity.name), name)
            let entity = try! context.fetch(fetchRequest).first!
            self = .scheme(entity)
        }
    }

    var description: String {
        switch self {
        case .text: return "text"
        case .number: return "number"
        case .scheme(let name): return name.name!
        }
    }
}

final class FieldViewModel: ObservableObject, Identifiable {
    var id: UUID
    var title: String
    var kind: KindFull
    var value: String
    let context: NSManagedObjectContext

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
        let fetchRequest = NSFetchRequest<CustomFieldEntity>(entityName: "CustomFieldEntity")
        let entity = try! context.fetch(fetchRequest)
        return [.text, .number] + entity.map(KindFull.scheme)
    }
}
