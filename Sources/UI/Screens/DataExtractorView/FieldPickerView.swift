import SwiftUI

@MainActor
protocol FieldPickerViewCoordinator: AnyObject {
    func showDataExtractor(text: String)
    func dismiss()
}

struct FieldPickerView: View {
    @State var fields = [FieldPickerItem]()
    @State var error: Error?
    let data: Data
    weak var coordinator: FieldPickerViewCoordinator?

    var body: some View {
        List {
            ForEach(fields, id: \.id) { field in
                Button(action: {
                    coordinator?.showDataExtractor(text: field.value)
                }, label: {
                    VStack(alignment: .leading) {
                        Text(field.title)
                        Text(field.value)
                    }
                })
            }
        }
        .onAppear {
            do {
                fields = try JournalError.wrap(JSONDecoder().decode([Field].self, from: data)).compactMap(FieldPickerItem.init)
            } catch {
                self.error = error
            }
        }
        .toolbar(content: {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel", action: {
                    coordinator?.dismiss()
                })
            }
        })
        .errorAlert(error: $error)
    }
}

struct FieldPickerItem {
    let id: UUID
    let title: String
    let value: String
    
    init?(field: Field) {
        id = field.id
        title = field.title
        switch field.kind {
        case .text(let text), .number(let text), .note(let text):
            value = text
        case .actionLink(_, let variableValues):
            value = variableValues.map({ variable, value in "\(variable): \(value)" }).joined(separator: ", ")
        case .attachment(let attachment):
            value = attachment?.fileName ?? ""
        case .unsupported:
            return nil
        }
    }
}
