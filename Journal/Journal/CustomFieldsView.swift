import SwiftUI
import CoreData

struct CustomFieldsView: View {
    @ObservedObject var viewModel: CustomFieldsViewModel

    var body: some View {
        VStack {
            Button("add", action: viewModel.add)
            List(viewModel.fields, rowContent: { vm in
                Text(vm.title)
            })
        }.onAppear(perform: viewModel.fetch)
    }
}

final class CustomFieldsViewModel: ObservableObject {
    @Published var fields = [CustomFieldViewModel]()
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func add() {
        let entity = CustomFieldEntity(context: context)
//        showTemplate?(TemplateViewModel(context: context, entity: entity))
    }

    func fetch() {
        let fetchRequest = CustomFieldEntity.sortedFetchRequest
        let entities = try! context.fetch(fetchRequest)
        fields = entities.map(CustomFieldViewModel.init)
    }
}

final class CustomFieldViewModel: ObservableObject, Identifiable {
    @Published var title: String
    private let entity: CustomFieldEntity
    var id: String { title }

    init(entity: CustomFieldEntity) {
        title = entity.name
        self.entity = entity
    }
}

final public class CustomFieldEntity: NSManagedObject, Managed {
    @NSManaged fileprivate(set) var name: String
    @NSManaged fileprivate(set) var schemes: Set<SchemeEntity>

    fileprivate var mutableSchemes: NSMutableSet {
        mutableSetValue(forKey: #keyPath(schemes))
    }
}
