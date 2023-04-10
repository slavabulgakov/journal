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
                    Button(item.title, action: { viewModel.editScheme(item) }).swipeActions {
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
            Button("save", action: viewModel.saveButtonTap).disabled(viewModel.isSaved)
        })
        .errorAlert(error: $viewModel.error)
    }
}
