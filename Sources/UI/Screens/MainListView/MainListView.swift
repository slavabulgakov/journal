import SwiftUI

struct MainListView: View {
    @ObservedObject var viewModel: MainListViewModel
    @State private var filePickerIsShown = false

    init(viewModel: MainListViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        List {
            Section("Main menu") {
                ForEach(viewModel.items) {  item in
                    Button(item.title, action: {
                        viewModel.tap(item: item)
                    })
                }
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
            Section("App information") {
                HStack {
                    Text("App version")
                    Spacer()
                    Text(viewModel.appVersion)
                }
            }
        }
        .navigationTitle(viewModel.title)
        .fileImporter(isPresented: $filePickerIsShown, allowedContentTypes: [.item], allowsMultipleSelection: false, onCompletion: viewModel.importFromFile(_:))
        .errorAlert(error: $viewModel.error)
    }
}
