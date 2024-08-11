import SwiftUI

extension EditFieldView {
    @ViewBuilder
    func makeAttachmentView(value: Binding<Attachment?>) -> some View {
        if let fileName = value.wrappedValue?.fileName {
            Text(fileName)
        } else {
            EmptyView()
        }
    }
}
