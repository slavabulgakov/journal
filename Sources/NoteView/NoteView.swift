import SwiftUI
import CoreData

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel

    var body: some View {
        VStack {
            List {
                if viewModel.editing {
                    TextField("title", text: $viewModel.title)
                    ForEach(viewModel.fields, content: FieldSection.init)
                    Button("add", action: viewModel.add)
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
                Button("save", action: viewModel.save)
            } else {
                Button("edit", action: viewModel.edit)
            }
        }
        .errorAlert(error: $viewModel.error)
    }
}
