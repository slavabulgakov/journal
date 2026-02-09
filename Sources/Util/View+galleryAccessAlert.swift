import SwiftUI

extension View {
    private func openSettingsApp() {
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(settingsUrl)
    }

    func galleryAccessAlert(isPresented: Binding<Bool>) -> some View {
        alert("Gallery access is required.", isPresented: isPresented, actions: {
            Button("Yes", action: openSettingsApp)
            Button("No", role: .cancel, action: {})
        }, message: {
            Text("You have not given permission to access the gallery. To be able to use this function, you must reactivate the permission in your settings. Please note that the app will restart after changing the authorization and your previous entries will be lost. Do you want to go to the settings?")
        })
    }
}
