import Foundation

enum EditFieldItem: Identifiable {
    case regular(EditFieldViewModel)
    case map(EditFieldMapViewModel)

    var id: UUID {
        switch self {
        case .regular(let vm): return vm.id
        case .map(let vm): return vm.id
        }
    }

    @MainActor
    var isEmpty: Bool {
        switch self {
        case .regular(let vm): return vm.isEmpty
        case .map(let vm): return vm.isEmpty
        }
    }
}
