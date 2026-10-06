import Combine
import Foundation

@MainActor
protocol NoteStrategy: AnyObject {
    var mode: CurrentValueSubject<NoteViewModel.Mode, Never> { get }
    var isCancelButtonShown: Bool { get }
    var isDeleteButtonShown: Bool { get }
    var isMoveButtonShown: Bool { get }
    var isTrashed: Bool { get }
    func edit()
    func save() throws(JournalError)
    func cancel()
    func addTextField(_ text: String) throws(JournalError)
    func trackSeenEvent()
    func delete() throws(JournalError)
    func moveToTrash() throws(JournalError)
    func recover() throws(JournalError)
    func move()
}
