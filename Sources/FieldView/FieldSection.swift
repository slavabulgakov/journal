import SwiftUI
import CoreData

struct FieldSection: View {
    @ObservedObject var viewModel: FieldViewModel
    @State private var showingOptions = false

    var body: some View {
        Section {
            TextField("title", text: $viewModel.title)
            Button(viewModel.kind.description) {
                showingOptions = true
            }.confirmationDialog("Select", isPresented: $showingOptions) {
                ForEach(viewModel.fetch(), id: \.self) { kind in
                    Button(kind.description) {
                        viewModel.kind = kind
                    }
                }
            }.tint(viewModel.color)
            TextField("value", text: $viewModel.value)
        }.errorAlert(error: $viewModel.error)
    }
}

enum KindFull: CustomStringConvertible, Hashable {
    case text
    case number
    case scheme(CustomFieldEntity)
    case undefined

    init(_ kind: Kind, context: NSManagedObjectContext) {
        switch kind {
        case .text: self = .text
        case .number: self = .number
        case .scheme(let name):
            do {
                let fetchRequest = CustomFieldEntity.fetchRequest()
                fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(CustomFieldEntity.name), name)
                let entity = try context.fetch(fetchRequest).first.unwrap()
                self = .scheme(entity)
            } catch {
                self = .undefined
            }
        }
    }

    var description: String {
        switch self {
        case .text: return "text"
        case .number: return "number"
        case .scheme(let name): return name.name!
        case .undefined: return "undefined"
        }
    }
}
