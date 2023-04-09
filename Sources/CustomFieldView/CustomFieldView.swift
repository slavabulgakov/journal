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
        .toolbar(content: {
            if !viewModel.isSaved {
                Button("save", action: viewModel.saveButtonTap)
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}
