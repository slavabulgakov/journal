import Combine
import Foundation

@MainActor
protocol NoteStrategy: AnyObject {
    var data: Data? { get }
    var mode: CurrentValueSubject<NoteViewModel.Mode, Never> { get }
    func edit()
    func save() throws
    func cancel()
}
