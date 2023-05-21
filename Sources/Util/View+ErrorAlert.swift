import SwiftUI

extension View {
    func errorAlert(error: Binding<Error?>) -> some View {
        alert(error.wrappedValue?.localizedDescription ?? "", isPresented: .constant(error.wrappedValue != nil), actions: { Button("Close", action: { error.wrappedValue = nil }) })
    }
}
