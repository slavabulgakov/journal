import CoreData

final class FolderSettingsViewModel: BaseViewModel {
    @Published var folderName: String
    var templateTitle: String {
        let templateTitle = (template?.title).map { String(localized: "Template: \($0)") }
        return "\(templateTitle, default: String(localized: "Set template…"))"
    }
    var isRemoveTemplateButtonShown: Bool { template != nil }
    var navigationTitle: LocalizedStringResource { folder == nil ? "New folder" : "Folder settings" }
    private let coordinator: FolderSettingsViewCoordinator
    private let viewContext: NSManagedObjectContext
    private var folder: Folder?
    @Published var template: Note?
    private let analytics: AnalyticsManagerProtocol

    init(coordinator: FolderSettingsViewCoordinator, folder: EntityID<Folder>?, contextProvider: ContextProvider, analytics: AnalyticsManagerProtocol) {
        viewContext = contextProvider.viewContext
        self.coordinator = coordinator
        self.analytics = analytics
        let folder = folder?.object(from: viewContext)
        self.folder = folder
        folderName = folder?.title ?? "New folder"
        template = folder?.template
    }

    func trackSeenEvent() {
        analytics.track(FolderTracking.Screen.folderSettings)
    }

    func save() {
        run { () throws(JournalError) in
            let isNew = self.folder == nil
            let entity = self.folder ?? Folder.insert(into: viewContext)
            entity.change(title: folderName, template: template)
            try viewContext.journal.save()
            if isNew {
                analytics.track(FolderTracking.Event.created)
            } else {
                analytics.track(FolderTracking.Event.updated)
            }
            coordinator.dismissAndReturn(entity)
        }
    }

    func cancel() {
        coordinator.dismiss()
    }

    func showTemplatePicker() {
        coordinator.showTemplatePicker() { [weak self] template in
            self?.template = template
            self?.analytics.track(FolderTracking.Event.templateSet)
        }
    }

    func removeTemplate() {
        template = nil
        analytics.track(FolderTracking.Event.templateRemoved)
    }
}
