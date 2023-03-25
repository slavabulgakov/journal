import SwiftUI
import CoreData

struct TemplateView: View {
    @ObservedObject var viewModel: TemplateViewModel

    var body: some View {
        VStack {
            TextField("title", text: $viewModel.title)
            Button("add", action: viewModel.add)
            Button("save", action: viewModel.save)
            List(viewModel.fields, rowContent: FieldSection.init)
        }
        .onAppear(perform: viewModel.loadFields)
        .errorAlert(error: $viewModel.error)
    }
}
