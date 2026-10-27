import SwiftUI

extension View {
    func errorAlert(error: Binding<JournalError?>) -> some View {
        alert(error: error) {
            Button("Close", action: { error.wrappedValue = nil })
        }
    }
}
