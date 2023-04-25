import SwiftUI
import CoreData

struct CustomFieldView: View {
    @ObservedObject var viewModel: CustomFieldViewModel

    var body: some View {
        VStack {
            List {
                Section {
                    TextField("title", text: $viewModel.title)
                }
                ForEach(viewModel.schemes) { item in
                    Button(item.title, action: { viewModel.edit(item: item) }).swipeActions {
                        Button("delete", action: {
                            withAnimation {
                                viewModel.deleteScheme(item: item)
                            }
                        }).tint(.red)
                    }
                }
                Section {
                    Button("add scheme", action: viewModel.addScheme)
                }
            }
        }
        .onAppear(perform: viewModel.fetch)
        .navigationTitle("Custom field")
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save", action: viewModel.saveButtonTap).disabled(viewModel.isSaved)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: viewModel.cancel)
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}
