import SwiftUI

struct MainListView: View {
    @ObservedObject var viewModel: MainListViewModel
    @State private var filePickerIsShown = false

    init(viewModel: MainListViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        List {
            Section {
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
            Section(content: {}, footer: {
                Text("App version: \(viewModel.appVersion)")
                    .onTapGesture(count: Constants.showDebugPanelTapNumberThreshold, perform: {
                        NotificationCenter.default.post(name: .debugPanelHasActivated, object: nil)
                    })
            })
        }
        .fileImporter(isPresented: $filePickerIsShown, allowedContentTypes: [.item], allowsMultipleSelection: false, onCompletion: viewModel.importFromFile(_:))
        .navigationTitle("Menu")
        .errorAlert(error: $viewModel.error)
    }
}
