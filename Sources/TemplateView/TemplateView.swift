import SwiftUI
import CoreData

struct TemplateView: View {
    @ObservedObject var viewModel: TemplateViewModel

    var body: some View {
        VStack {
            List {
                Section {
                    TextField("title", text: $viewModel.title)
                }
                ForEach(viewModel.fields) { item in
                    FieldSection(viewModel: item, delete: viewModel.delete)
                }
                Section {
                    Button("add", action: viewModel.add)
                }
            }
        }
        .onAppear(perform: viewModel.loadFields)
        .navigationTitle("TemplateView")
        .toolbar(content: {
            Button("save", action: viewModel.save)
        })
        .errorAlert(error: $viewModel.error)
    }
}
