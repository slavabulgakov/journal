import SwiftUI

@MainActor
protocol ImportFieldsViewCoordinatorProtocol: AnyObject {
    func showNotePicker(onFinish: @escaping (PickedNote?) -> Void)
    func showPremiumLimitWarning(
        maxNotesCount: Int,
        activeNotesCount: Int,
        onFinish: @escaping (Bool) -> Void
    )
    func cancelSharing()
    func completeSharing()
    func openNoteInApp(noteId: String) throws(JournalError)
}
