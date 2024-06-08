import CoreData

final class FolderViewModel: BaseViewModel {
    @Published var folderName: String
    var templateName: String { template?.title ?? "No template" }
    var isRemoveTemplateButtonShown: Bool { template != nil }
    private let coordinator: FolderViewCoordinator
    private let context: NSManagedObjectContext
    private var folder: Folder?
    @Published var template: Note?

    init(_ context: NSManagedObjectContext, coordinator: FolderViewCoordinator, folder: Folder?) {
        self.context = context
        self.coordinator = coordinator
        self.folder = folder
        folderName = folder?.title ?? "New folder"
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
            coordinator.dismissAndReturn(entity)
        }
    }

    @MainActor 
    func cancel() {
        coordinator.dismiss()
    }

    func showTemplatePicker() {
        coordinator.showTemplatePicker() { [weak self] template in
            self?.template = template
        }
    }

    func removeTemplate() {
        template = nil
    }
}
