import Foundation

enum FieldItem: Identifiable {
    case regular(FieldViewModel)
    case location(LocationFieldViewModel)

    var id: UUID {
        switch self {
        case .regular(let vm): return vm.id
        case .location(let vm): return vm.id
        }
    }
}
