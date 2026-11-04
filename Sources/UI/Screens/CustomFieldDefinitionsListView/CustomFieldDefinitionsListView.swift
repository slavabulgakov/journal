import SwiftUI
import CoreData

struct CustomFieldDefinitionsListView: View {
    @ObservedObject var viewModel: CustomFieldDefinitionsListViewModel
    @ObservedObject var syncMonitor: SyncMonitor
    @StateObject var entityCountMonitor: EntityCountMonitor<CustomFieldDefinition>
    @State private var filesPickerIsShown = false

    private var showDeleteAlert: Binding<Bool> {
        Binding(
            get: { customFieldDefinitionToDelete != nil },
            set: { value in
                if !value {
                    customFieldDefinitionToDelete = nil
                }
            }
        )
    }
    @State private var customFieldDefinitionToDelete: CustomFieldDefinition?

    init(viewModel: CustomFieldDefinitionsListViewModel, syncMonitor: SyncMonitor, persistentContainer: NSPersistentContainer) {
        self.viewModel = viewModel
        self.syncMonitor = syncMonitor
        let monitor = EntityCountMonitor(makeFetchRequest: viewModel.makeFetchRequestFactory(), persistentContainer: persistentContainer)
        _entityCountMonitor = StateObject(wrappedValue: monitor)
    }

    var body: some View {
        ListView<CustomFieldDefinitionListItemView>(
            makeFetchRequest: viewModel.makeFetchRequest,
            headerItems: [],
            footersItems: [],
            swipeAction: viewModel.swipeAction,
            onTap: viewModel.tap,
            onDelete: { customFieldDefinition in
                customFieldDefinitionToDelete = customFieldDefinition
            },
            viewContext: viewModel.viewContext
        )
        .onAppear(perform: viewModel.trackSeenEvent)
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Add", systemImage: "plus", action: viewModel.add)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Import", systemImage: "square.and.arrow.down", action: { filesPickerIsShown = true })
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Gallery", systemImage: "square.grid.2x2", action: viewModel.showGallery)
            }
        })
        .environment(
            \.emptyListOverlayContent,
             EmptyListOverlayContent(
                title: "No fields",
                description: "Create a new field by tapping the + button above.",
                systemImage: "list.bullet"
             )
        )
        .navigationTitle("Fields", isSyncing: syncMonitor.isInProgress, count: entityCountMonitor.count)
        .alert(error: $viewModel.error) {}
        .alert("Remove \"\(customFieldDefinitionToDelete?.name, default: "")\"?", isPresented: showDeleteAlert, presenting: customFieldDefinitionToDelete) { customFieldDefinition in
            Button("Delete", role: .destructive) {
                viewModel.delete(customFieldDefinition)
            }
            Button("Cancel", role: .cancel, action: {})
        } message: { _ in
            Text("Once deleted, this custom field definition cannot be restored.")
        }
        .fileImporter(
            isPresented: $filesPickerIsShown,
            allowedContentTypes: [.fild],
            allowsMultipleSelection: false,
            onCompletion: { result in
                viewModel.showImportFildView(result)
            })
    }
}
