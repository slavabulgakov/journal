import SwiftUI

@MainActor
protocol ShareContenViewCoordinatorProtocol: AnyObject {
    func showNotePicker(onFinish: @escaping (PickedNote) -> Void)
    func cancelSharing()
    func completeSharing()
    func openNoteInApp(noteId: String) throws(JournalError)
    func showWebBrowser(_ url: Binding<URL?>, state: Published<ShareContentWebBrowserState?>)
    func dismissWebBrowser()
    func dismissWebBrowser() async
}
