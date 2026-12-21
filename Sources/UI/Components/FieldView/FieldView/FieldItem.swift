import Foundation

enum FieldItem: Identifiable {
    case regular(FieldViewModel)
    case map(FieldMapViewModel)

    var id: UUID {
        switch self {
        case .regular(let vm): return vm.id
        case .map(let vm): return vm.id
        }
    }
}
