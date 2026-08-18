import Combine
import Foundation

@MainActor
protocol NoteStrategy: AnyObject {
    var mode: CurrentValueSubject<NoteViewModel.Mode, Never> { get }
    var isCancelButtonShown: Bool { get }
    func edit()
    func save() throws(JournalError)
    func cancel()
    func addTextField(_ text: String) throws(JournalError)
    func trackSeenEvent()
}
