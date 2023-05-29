import SwiftUI

struct Alert {
    let title: String
    let message: String?
    let actions: [Action]

    struct Action {
        let title: String
        let handler: () -> Void
        let role: ButtonRole?
    }

    init(title: String, message: String? = nil, okay: @escaping () -> Void) {
        self.title = title
        self.message = message
        self.actions = [Action(title: "OK", handler: okay, role: nil)]
    }

    init(title: String, message: String? = nil, actions: [Action]) {
        self.title = title
        self.message = message
        self.actions = actions
    }
}

extension View {
    func errorAlert(error: Binding<Error?>) -> some View {
        alert(error.wrappedValue?.localizedDescription ?? "", isPresented: .constant(error.wrappedValue != nil), actions: { Button("Close", action: { error.wrappedValue = nil }) })
    }

    func show(alert: Binding<Alert?>) -> some View {
        self.alert(
            alert.wrappedValue?.title ?? "",
            isPresented: .constant(alert.wrappedValue != nil),
            actions: {
                ForEach(alert.wrappedValue?.actions ?? [], id: \.title, content: { action in
                    Button(action.title, role: action.role, action: {
                        alert.wrappedValue = nil
                        action.handler()
                    })
                })
            }, message: {
                if let message = alert.wrappedValue?.message {
                    Text(message)
                }
            }
        )
    }
}
