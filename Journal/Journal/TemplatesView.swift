import SwiftUI
import CoreData

struct TemplatesView: View {
    @ObservedObject var viewModel: TemplatesViewModel

    var body: some View {
        VStack {
            Button("add", action: viewModel.add)
            List(viewModel.templates, rowContent: { vm in
                TemplateRowView(viewModel: vm, action: {
                    viewModel.show?(vm)
                })
            })
        }.onAppear(perform: viewModel.fetch)
    }
}

final class TemplatesViewModel: ObservableObject {
    @Published var templates = [TemplateViewModel]()
    var show: ((TemplateViewModel) -> Void)?
    var showTemplate: ((TemplateViewModel) -> Void)?
    private let context: NSManagedObjectContext

    init(context: NSManagedObjectContext) {
        self.context = context
    }

    func add() {
        let entity = TemplateEntity(context: context)
        showTemplate?(TemplateViewModel(context: context, entity: entity))
    }

    func fetch() {
        let fetchRequest = NSFetchRequest<TemplateEntity>(entityName: "TemplateEntity")
        let entities = try! context.fetch(fetchRequest)
        templates = entities.map({ entity in
            TemplateViewModel(context: context, entity: entity)
        })
    }
}

struct TemplateRowView: View {
    @ObservedObject var viewModel: TemplateViewModel
    let action: () -> Void

    var body: some View {
        Button(viewModel.title, action: action)
    }
}
