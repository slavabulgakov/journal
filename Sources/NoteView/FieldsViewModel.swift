import SwiftUI
import CoreData
import Combine

final class FieldsViewModel: ObservableObject {
    @Published var fields = [EditFieldViewModel]()
    @Published var viewFields = [ViewField]()
    var data: Data {
        get throws {
            try JSONEncoder().encode(fields.map(FieldDTO.init))
        }
    }
    private let context: NSManagedObjectContext
    private let addActionLink: () -> AnyPublisher<ActionLinksListItem, Never>
    private let showFile: (URL) -> Void
    
    init(
        _ context: NSManagedObjectContext,
        addActionLink: @escaping () -> AnyPublisher<ActionLinksListItem, Never>,
        showFile: @escaping (URL) -> Void
    ) {
        self.context = context
        self.addActionLink = addActionLink
        self.showFile = showFile
    }
    
    func add() {
        fields.append(EditFieldViewModel(context: context, addActionLink: addActionLink, delete: { [weak self] in
            self?.delete(item: $0)
        }, showFile: showFile))
    }

    private func delete(item: EditFieldViewModel) {
        fields.removeAll(where: { $0.id == item.id })
    }
    
    func load(data: Data) throws {
        viewFields = try JSONDecoder().decode([FieldDTO].self, from: data).map({ ViewField($0, context: context, showFile: showFile) })
    }

    func fulfill(data: Data) throws {
        fields = try JSONDecoder().decode([FieldDTO].self, from: data).map({
            try EditFieldViewModel(
                field: $0,
                context: context,
                addActionLink: addActionLink,
                delete: { [weak self] in
                    self?.delete(item: $0)
                },
                showFile: showFile
            )
        })
    }
}
