import SwiftUI
import CoreData
import Combine

final class TemplatesListViewModel: BaseViewModel, ListViewModel {
    let showNotes: ((TemplateListItem) -> Void)
    let context: NSManagedObjectContext
    let isFolderList = true
    @Published var dataSource: DataSource<TemplateEntity, TemplateListItem>
    var items: [TemplateListItem] { dataSource.items }
    var editTemplate: ((TemplateListItem?) -> Void)
    var title: String = "TemplatesListViewModel"
    private var cancellable: AnyCancellable?

    init(context: NSManagedObjectContext,
         showNotes: @escaping ((TemplateListItem) -> Void),
         editTemplate: @escaping ((TemplateListItem?) -> Void)) {
        self.context = context
        self.showNotes = showNotes
        self.editTemplate = editTemplate
        dataSource = DataSource(context: context, fetchRequest: TemplateEntity.sortedFetchRequest, map: TemplateListItem.init)
        super.init()
        cancellable = dataSource.objectWillChange.sink { _ in
            self.objectWillChange.send()
        }
    }

    func add() {
        editTemplate(nil)
    }

    func fetch() {
        run {
            try dataSource.fetch()
            log()
        }
    }

    func tap(item: TemplateListItem) {
        showNotes(item)
    }

    func edit(item: TemplateListItem) {
        editTemplate(item)
    }
}
