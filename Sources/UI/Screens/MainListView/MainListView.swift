import SwiftUI

struct MainListView: View {
    @ObservedObject var viewModel: MainListViewModel
    private var coordinator: MainListViewCoordinator
    @State private var filePickerIsShown = false

    init(viewModel: MainListViewModel, coordinator: MainListViewCoordinator) {
        self.viewModel = viewModel
        self.coordinator = coordinator
    }

    var body: some View {
        List {
            Section {
                Button("Folders", action: coordinator.showFoldersList)
                Button("Action Links", action: coordinator.showActionLinks)
                Button("Trash", action: coordinator.showTrash)
            }
            Section {
                Menu {
                    Button("File...", action: { filePickerIsShown.toggle() })
                    Button("Text...", action: viewModel.importFromText)
                        .onAppear(perform: viewModel.checkPasteboardContent)
                    if viewModel.hasPasteboardContent {
                        Button("Paste...", action: viewModel.importFromPasteboard)
                    }
                } label: {
                    HStack {
                        Text("Import...")
                        Spacer()
                        Image(systemName: "square.and.arrow.down")
                    }
                }
            }
            Section(content: {}, footer: {
                Text("App version: \(viewModel.appVersion)")
                    .debugPanelGesture()
            })
        }
        .fileImporter(isPresented: $filePickerIsShown, allowedContentTypes: [.item], allowsMultipleSelection: false, onCompletion: viewModel.importFromFile(_:))
        .navigationTitle("Menu")
        .errorAlert(error: $viewModel.error)
    }
}
