import Combine
import Foundation

@MainActor
protocol NoteViewModelOperation: AnyObject {
    var title: String { get }
    var data: Data? { get }
    var mode: CurrentValueSubject<NoteViewModel.Mode, Never> { get }
    func edit()
    func save() throws
    func cancel()
}
