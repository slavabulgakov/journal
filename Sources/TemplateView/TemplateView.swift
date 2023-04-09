import SwiftUI
import CoreData

struct TemplateView: View {
    @ObservedObject var viewModel: TemplateViewModel

    var body: some View {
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
        let viewModel = TemplateViewModel(context: NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType), entity: nil, back: {})

        NavigationView {
            TemplateView(viewModel: viewModel)
        }
    }
}
#endif
