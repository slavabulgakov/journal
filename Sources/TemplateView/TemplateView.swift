import SwiftUI
import CoreData
import Combine

struct TemplateView: View {
    @ObservedObject var viewModel: TemplateViewModel

    var body: some View {
        List {
            Section {
                TextInput("Title", text: $viewModel.title)
            }
            ForEach(viewModel.fields, content: FieldSection.init)
            Section {
                Button("Add", action: viewModel.add)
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

#if DEBUG
struct TemplateView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = TemplateViewModel(
            coreData: CoreData(),
            entity: nil,
            edit: { _ in },
            back: { _ in },
            addCustomField: { Empty().eraseToAnyPublisher() }
        )

        NavigationView {
            TemplateView(viewModel: viewModel)
        }
    }
}
#endif
