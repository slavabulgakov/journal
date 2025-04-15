import SwiftUI

extension EditFieldView {
    struct AttachmentView: View {
        @ObservedObject var viewModel: EditFieldViewModel.Kind.AttachmentViewModel

        var body: some View {
            if let fileName = viewModel.value?.fileName {
                Text(fileName)
            } else {
                Text("Empty").foregroundStyle(.gray)
            }
        }
    }
}
