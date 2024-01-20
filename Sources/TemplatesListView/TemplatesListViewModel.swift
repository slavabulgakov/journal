import SwiftUI
import CoreData
import Combine

final class TemplatesListViewModel: BaseViewModel, ListViewModel {
    struct ShowNotesModel {
        let entity: TemplateEntity
        let shouldCreateNewNote: Bool
    }
    let context: NSManagedObjectContext
    let isFolderList = true
    @Published var dataSource: DataSource<TemplateEntity, TemplateListItem>
    var items: [TemplateListItem] { dataSource.items }
    var editTemplate: ((TemplateListItem?) -> AnyPublisher<TemplateEntity, Never>)
    var title: String = "Folders"
    private let showNotes: ((ShowNotesModel) -> Void)
    private var cancellables = [AnyCancellable]()
    @Published var selection: NSManagedObjectID?

    init(context: NSManagedObjectContext,
         showNotes: @escaping ((ShowNotesModel) -> Void),
         editTemplate: @escaping ((TemplateListItem?) -> AnyPublisher<TemplateEntity, Never>)) {
        self.context = context
        self.showNotes = showNotes
        self.editTemplate = editTemplate
        dataSource = DataSource(context: context, fetchRequest: TemplateEntity.makeSortedUndeletedFetchRequest(), map: TemplateListItem.init)
        super.init()
        dataSource.objectWillChange.sink { [objectWillChange] _ in
            objectWillChange.send()
        }.store(in: &cancellables)
    }

    func add() {
        editTemplate(nil).sink(receiveValue: { entity in
            self.showNotes(ShowNotesModel(entity: entity, shouldCreateNewNote: true))
        }).store(in: &cancellables)
    }

    func fetch() {
        run {
            try dataSource.fetch()
            log()
        }
    }

    func tap(item: TemplateListItem) {
        showNotes(ShowNotesModel(entity: item.entity, shouldCreateNewNote: false))
    }

    func edit(item: TemplateListItem) {
        _ = editTemplate(item)
    }
}
