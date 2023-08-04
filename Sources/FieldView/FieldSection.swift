import SwiftUI
import CoreData

struct FieldSection: View {
    @ObservedObject var viewModel: FieldViewModel
    @State private var actionSheetIsShown = false
    @State private var filePickerIsShown = false

    var body: some View {
        Section {
            TextInput("Title", text: $viewModel.title)
            Button(viewModel.kind.description) {
                actionSheetIsShown = true
            }.confirmationDialog("Select", isPresented: $actionSheetIsShown) {
                ForEach(viewModel.kinds, id: \.self) { kind in
                    Button(kind.description) {
                        viewModel.kind = kind
                    }
                }
                Button("Add field...", action: viewModel.addCustomField)
            }.tint(viewModel.color)
            switch viewModel.kind {
            case .custom:
                if $viewModel.values.count == 0 {
                    Text("There is no slots for values.")
                } else {
                    ForEach($viewModel.values, id: \.id, content: { value in
                        TextInput("Value", text: value.text)
                    })
                }
            case .text:
                TextInput("Text", text: $viewModel.text)
            case .number:
                TextInput("Number", text: $viewModel.text)
            case .note:
                TextEditor(text: $viewModel.text).frame(minHeight: 50)
            case .attachment:
                Button {
                    filePickerIsShown.toggle()
                } label: {
                    Text(viewModel.isEmpty ? "Add attachment..." : viewModel.value)
                }.fileImporter(isPresented: $filePickerIsShown, allowedContentTypes: [.item], allowsMultipleSelection: false, onCompletion: { result in
                    switch result {
                    case .success(let urls):
                        if let url = urls.first {
                            viewModel.addAttachment(url: url)
                        }
                    case .failure:
                        break
                    }
                })
            case .undefined:
                Text("undefined")
            }
        }
        .swipeActions {
            Button(role: .destructive, action: viewModel.delete, label: { Label("delete", systemImage: "trash") })
        }
        .errorAlert(error: $viewModel.error)
    }
}
