import Foundation

@MainActor
protocol EditFieldViewModelDelegate: AnyObject {
    func deleteField(withID id: UUID)
}
