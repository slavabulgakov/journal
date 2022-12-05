import SwiftUI

struct NoteView: View {
    @ObservedObject var viewModel: NoteViewModel

    var body: some View {
        VStack {
            Button("add", action: viewModel.add)
            Button("save", action: viewModel.save)
            List(viewModel.fields, rowContent: FieldView.init)
        }
    }
}

final class NoteViewModel: ObservableObject {
    @Published var fields = [FieldViewModel]()

    func add() {
        fields.append(FieldViewModel(id: UUID(), title: "", kind: .text, value: ""))
    }

    func save() {

    }
}
