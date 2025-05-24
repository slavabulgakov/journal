import SwiftUI

@MainActor
protocol ShareContenViewCoordinator: AnyObject {
    func showNotePicker(onFinish: @escaping (Note) -> Void)
    func cancelSharing()
    func completeSharing()
    func openNoteInApp(noteId: String) throws(JournalError)
    func showBrowser(_ url: Binding<URL?>, state: Published<ShareContentBrowserState?>)
    func dismissBrowser()
    func dismissBrowser() async
}
