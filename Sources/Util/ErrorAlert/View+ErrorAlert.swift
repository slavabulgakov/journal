import SwiftUI

extension View {
    func errorAlert(error: Binding<Error?>) -> some View {
        alert(
            "Error",
            isPresented: .constant(error.wrappedValue != nil),
            actions: { Button("Close", action: { error.wrappedValue = nil }) },
            message: { Text(error.wrappedValue?.localizedDescription ?? "") }
        )
    }
}
