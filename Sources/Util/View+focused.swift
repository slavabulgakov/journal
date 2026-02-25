import SwiftUI

extension View {
    @ViewBuilder
    func focused(
        _ focusedField: FocusState<AnyHashable?>.Binding,
        equals value: AnyHashable,
        when condition: Bool
    ) -> some View {
        if condition {
            self.focused(focusedField, equals: value)
        } else {
            self
        }
    }
}
