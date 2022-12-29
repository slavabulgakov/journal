import SwiftUI

struct FieldView: View {
    @ObservedObject var viewModel: FieldViewModel
    @State private var showingOptions = false

    var body: some View {
        HStack {
            TextField("title", text: $viewModel.title)
            Button(viewModel.kind.description) {
                showingOptions = true
            }.confirmationDialog("Select", isPresented: $showingOptions) {
                ForEach(FieldViewModel.Kind.allCases, id: \.self) { kind in
                    Button(kind.description) {
                        viewModel.kind = kind
                    }
                }
            }
            TextField("value", text: $viewModel.value)
        }
    }
}

final class FieldViewModel: Identifiable, ObservableObject, Codable {
    enum Kind: CustomStringConvertible, CaseIterable, Codable {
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

    init(id: UUID, title: String, kind: Kind, value: String) {
        self.id = id
        self.title = title
        self.kind = kind
        self.value = value
    }
}
