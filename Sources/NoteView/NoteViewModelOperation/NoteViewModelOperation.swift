import Combine
import Foundation

@MainActor
protocol NoteViewModelOperation: AnyObject {
    var title: String { get }
    var data: Data? { get }
    var isEditMode: CurrentValueSubject<Bool, Never> { get }
    var noteDidUpdate: (() -> Void)? { get set }
    func edit()
    func save() -> Note
    func cancel()
    func addActionLink() -> AnyPublisher<ActionLinksListItem, Never>
    func showFile(_ url: URL) -> Void
}
