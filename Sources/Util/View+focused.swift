import SwiftUI

extension View {
    @ViewBuilder
    func focused<Value: Hashable>(
        _ focusedField: FocusState<Value?>.Binding,
        equals value: Value,
        when condition: Bool
    ) -> some View {
        if condition {
            self.focused(focusedField, equals: value)
        } else {
            self
        }
    }
}
