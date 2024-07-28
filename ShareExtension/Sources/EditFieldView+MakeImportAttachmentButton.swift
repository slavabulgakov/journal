import SwiftUI

extension EditFieldView {
    @ViewBuilder
    func makeImportAttachmentButton(value: Binding<Attachment?>) -> some View {
        if let fileName = value.wrappedValue?.fileName {
            Text(fileName)
        } else {
            EmptyView()
        }
    }
}
