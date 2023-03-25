import SwiftUI
import CoreData

struct TemplateView: View {
    @ObservedObject var viewModel: TemplateViewModel

    var body: some View {
        VStack {
            TextField("title", text: $viewModel.title)
            List(viewModel.fields, rowContent: FieldSection.init)
            Button("add", action: viewModel.add)
        }
        .onAppear(perform: viewModel.loadFields)
        .navigationTitle("TemplateView")
        .toolbar(content: {
            Button("save", action: viewModel.save)
        })
        .errorAlert(error: $viewModel.error)
    }
}
