import Foundation

enum EditFieldItem: Identifiable {
    case regular(EditFieldViewModel)
    case location(EditLocationFieldViewModel)

    var id: UUID {
        switch self {
        case .regular(let vm): return vm.id
        case .location(let vm): return vm.id
        }
    }

    @MainActor
    var isEmpty: Bool {
        switch self {
        case .regular(let vm): return vm.isEmpty
        case .location(let vm): return vm.isEmpty
        }
    }
}
