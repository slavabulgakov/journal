@MainActor
protocol ShareContenViewCoordinator {
    func showNotePicker(onFinish: @escaping (Note) -> Void)
    func cancelSharing()
    func completeSharing()
    func openNoteInApp(noteId: String) throws(JournalError)
}
