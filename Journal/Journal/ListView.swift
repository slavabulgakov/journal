import SwiftUI
import CoreData

struct ListView<T: ListViewModel>: View {
    @ObservedObject var viewModel: T

    var body: some View {
        VStack {
            Button("add", action: viewModel.add)
            List(viewModel.items, rowContent: { vm in
                Button(vm.title, action: {
                    viewModel.show(item: vm)
                })
            })
        }.onAppear(perform: viewModel.fetch)
    }
}

protocol ListItem {
    var title: String { get }
}

protocol ListViewModel: ObservableObject {
    associatedtype T: Identifiable, ListItem
    var items: [T] { get }
    func add()
    func fetch()
    func show(item: T)
}

final class NotesViewModel: ListViewModel {
    @Published var items = [NoteViewModel]()
    var show: ((NoteViewModel) -> Void)
    private let context: NSManagedObjectContext
    private let templateViewModel: TemplateViewModel

    init(context: NSManagedObjectContext, templateViewModel: TemplateViewModel, show: @escaping ((NoteViewModel) -> Void)) {
        self.context = context
        self.templateViewModel = templateViewModel
        self.show = show
    }

    func add() {
        show(NoteViewModel.add(context: context, templateEntity: templateViewModel.entity))
    }

    func fetch() {
        let x = templateViewModel.entity.notes?.compactMap({ $0 as? NoteEntity
        }) ?? []
        items = x.map({ entity in
            NoteViewModel(context: context, entity: entity, templateEntity: templateViewModel.entity)
        })
    }

    func show(item: NoteViewModel) {
        self.show(item)
    }
}

struct NoteRowView: View {
    @ObservedObject var viewModel: NoteViewModel
    let action: () -> Void

    var body: some View {
        Button(viewModel.title, action: action)
    }
}
