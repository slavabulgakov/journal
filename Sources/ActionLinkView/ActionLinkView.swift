import SwiftUI
import CoreData

struct ActionLinkView: View {
    @ObservedObject var viewModel: ActionLinkViewModel
    @State private var actionSheetIsShown = false

    var body: some View {
        VStack {
            List {
                Section {
                    TextInput("Title", text: $viewModel.title)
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
                    Button("Add scheme", action: viewModel.addScheme)
                }
                
                ForEach(viewModel.keyboards) { item in
                    Button(item.name, action: {
                        actionSheetIsShown = true
                    }).confirmationDialog("Select", isPresented: $actionSheetIsShown) {
                        ForEach(ActionLink.Keyboard.allCases, id: \.self) { keyboard in
                            Button(keyboard.name) {
                                item.keyboard = keyboard
                            }
                        }
                    }
                }
            }
        }
        .onAppear(perform: viewModel.fetch)
        .navigationTitle("Action Link")
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save", action: viewModel.saveButtonTap).disabled(viewModel.isSaved)
            }
            ToolbarItem(placement: .navigationBarLeading) {
                if !viewModel.isEditMode {
                    Button("Cancel", action: viewModel.cancel)
                }
            }
        })
        .errorAlert(error: $viewModel.error)
    }
}
