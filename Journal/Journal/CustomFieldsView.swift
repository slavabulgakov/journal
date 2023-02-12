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
    var show: (CustomFieldViewModel) -> Void

    init(context: NSManagedObjectContext, show: @escaping (CustomFieldViewModel) -> Void) {
        self.context = context
        self.show = show
    }

    func add() {
        show(CustomFieldViewModel(entity: CustomFieldEntity(context: context)))
    }

    func fetch() {
        let fetchRequest = CustomFieldEntity.fetchRequest()
        let entities = try! context.fetch(fetchRequest)
        fields = entities.map(CustomFieldViewModel.init)
    }
}

final class CustomFieldViewModel: ObservableObject, Identifiable {
    @Published var title: String
    private let entity: CustomFieldEntity
    var id: String { title }
    var schemes: [SchemeViewModel] {
        entity.schemes?.compactMap({ $0 as? SchemeEntity }).map(SchemeViewModel.init) ?? []
    }

    init(entity: CustomFieldEntity) {
        title = entity.name ?? ""
        self.entity = entity
    }
}
