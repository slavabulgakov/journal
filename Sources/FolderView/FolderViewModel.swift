import CoreData

final class FolderViewModel: BaseViewModel {
    @Published var folderName: String
    private let coordinator: FolderViewCoordinator
    private let onEdited: (Folder) -> Void
    private let context: NSManagedObjectContext
    private var entity: Folder?

    init(context: NSManagedObjectContext, coordinator: FolderViewCoordinator, entity: Folder?, onEdited: @escaping (Folder) -> Void) {
        self.context = context
        self.coordinator = coordinator
        self.entity = entity
        folderName = entity?.title ?? "New folder"
        self.onEdited = onEdited
    }

    @MainActor
    func save() {
        run {
            let entity = self.entity ?? Folder.insert(into: context)
            entity.change(title: folderName)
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
}
