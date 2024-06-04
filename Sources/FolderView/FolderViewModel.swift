import CoreData
import Combine

final class FolderViewModel: BaseViewModel {
    @Published var folderName: String
    var templateName: String { template?.title ?? "Select template note..." }
    private let coordinator: FolderViewCoordinator
    private let onEdited: (Folder) -> Void
    private let context: NSManagedObjectContext
    private var folder: Folder?
    private var cancellable: AnyCancellable?
    @Published var template: Note?

    init(context: NSManagedObjectContext, coordinator: FolderViewCoordinator, folder: Folder?, onEdited: @escaping (Folder) -> Void) {
        self.context = context
        self.coordinator = coordinator
        self.folder = folder
        folderName = folder?.title ?? "New folder"
        self.onEdited = onEdited
        template = folder?.template
    }

    @MainActor
    func save() {
        run {
            let entity = self.folder ?? Folder.insert(into: context)
            entity.change(title: folderName, template: template)
            if context.hasChanges {
                try annotateError(context.save())
            }
            coordinator.back({
                self.onEdited(entity)
            })
        }
    }

    @MainActor 
    func cancel() {
        coordinator.back({})
    }

    func showTemplatePicker() {
        cancellable = coordinator.showTemplatePicker().sink(receiveValue: { [weak self] template in
            self?.template = template
        })
    }
}
