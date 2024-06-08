import Combine
import Foundation

@MainActor
protocol NoteStrategy: AnyObject {
    var mode: CurrentValueSubject<NoteViewModel.Mode, Never> { get }
    func edit()
    func save() throws
    func cancel()
}
