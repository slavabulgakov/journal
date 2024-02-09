import SwiftUI
import CoreData
import Combine

final class FieldsViewModel: ObservableObject {
    @Published var fields = [FieldViewModel]()
    @Published var viewFields = [ViewField]()
    var data: Data {
        get throws {
            try JSONEncoder().encode(fields.map(FieldDTO.init))
        }
    }
    private let context: NSManagedObjectContext
    private let addCustomField: () -> AnyPublisher<CustomFieldsListItem, Never>
    private let showFile: (URL) -> Void
    
    init(
        _ context: NSManagedObjectContext,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>,
        showFile: @escaping (URL) -> Void
    ) {
        self.context = context
        self.addCustomField = addCustomField
        self.showFile = showFile
    }
    
    func add() {
        fields.append(FieldViewModel(context: context, addCustomField: addCustomField, delete: { [weak self] in
            self?.delete(item: $0)
        }, showFile: showFile))
    }

    private func delete(item: FieldViewModel) {
        fields.removeAll(where: { $0.id == item.id })
    }
    
    func load(data: Data) throws {
        viewFields = try JSONDecoder().decode([FieldDTO].self, from: data).map({ ViewField($0, context: context, showFile: showFile) })
    }

    func fulfill(data: Data) throws {
        fields = try JSONDecoder().decode([FieldDTO].self, from: data).map({
            try FieldViewModel(
                field: $0,
                context: context,
                addCustomField: addCustomField,
                delete: { [weak self] in
                    self?.delete(item: $0)
                },
                showFile: showFile
            )
        })
    }
}
