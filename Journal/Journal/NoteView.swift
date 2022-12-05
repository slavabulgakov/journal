import SwiftUI

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel

    var body: some View {
        VStack {
            Button("add", action: viewModel.add)
            List(viewModel.fields) { field in
                HStack {
                    TextField("title", text: Binding<String>(get: { field.title }, set: { field.title = $0 }))
                }
            }
        }
    }
}

final class NoteViewModel: ObservableObject {
    @Published var fields = [Field]()

    func add() {
        fields.append(Field(id: UUID(), title: "", kind: .text, value: ""))
    }
}

final class Field: Identifiable {
    enum Kind: CustomStringConvertible {
        case text
        case number

        var description: String {
            switch self {
            case .text: return "text"
            case .number: return "number"
            }
        }
    }

    var id: UUID
    var title: String
    var kind: Kind
    var value: String

    init(id: UUID, title: String, kind: Field.Kind, value: String) {
        self.id = id
        self.title = title
        self.kind = kind
        self.value = value
    }
}
