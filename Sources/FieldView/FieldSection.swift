import SwiftUI
import CoreData

struct FieldSection: View {
    @ObservedObject var viewModel: FieldViewModel
    @State private var showingOptions = false

    var body: some View {
        Section {
            TextField("title", text: $viewModel.title)
            Button(viewModel.kind.description) {
                showingOptions = true
            }.confirmationDialog("Select", isPresented: $showingOptions) {
                ForEach(viewModel.kinds, id: \.self) { kind in
                    Button(kind.description) {
                        viewModel.kind = kind
                    }
                }
                Button("add field...", action: viewModel.addCustomField)
            }.tint(viewModel.color)
            ForEach($viewModel.values, id: \.id, content: { value in
                switch viewModel.kind {
                case .note:
                    TextEditor(text: value.text).frame(minHeight: 50)
                case .text, .number, .custom, .undefined:
                    TextField("value", text: value.text)
                }
            })
        }
        .swipeActions {
            Button(role: .destructive, action: viewModel.delete, label: { Label("delete", systemImage: "trash") })
        }
        .errorAlert(error: $viewModel.error)
    }
}
