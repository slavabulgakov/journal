import SwiftUI
import CoreData

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel
    @FocusState private var focused: Bool

    var body: some View {
        VStack {
            List {
                if viewModel.editing {
                    Section {
                        TextField("title", text: $viewModel.title)
                    }
                    ForEach(viewModel.fields) { item in
                        FieldSection(viewModel: item, delete: viewModel.delete).focused($focused)
                    }
                    Section {
                        Button("add", action: viewModel.add)
                    }
                } else {
                    Section {
                        Text(viewModel.title)
                    }
                    ForEach(viewModel.fields, content: FieldView.init)
                }
            }
        }
        .onAppear(perform: viewModel.loadFields)
        .toolbar {
            if viewModel.editing {
                Button("save", action: {
                    focused = false
                    viewModel.save()
                })
            } else {
                Button("edit", action: viewModel.edit)
            }
        }
        .errorAlert(error: $viewModel.error)
    }
}
