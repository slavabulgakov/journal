import UIKit

protocol Action {
    var id: Int { get }
    var title: String { get }
    func execute(value: String)
}

struct CopyAction: Action {
    let id: Int
    var title: String { "Copy" }

    func execute(value: String) {
        UIPasteboard.general.string = value
    }
}

struct URLSchemeAction: Action {
    let id: Int
    var title: String { entity.name! }
    private let entity: SchemeEntity

    init(id: Int, entity: SchemeEntity) {
        self.id = id
        self.entity = entity
    }

    func execute(value: String) {
        let values = value.split(separator: ",")
        var result = entity.url!
        for (index, value) in values.enumerated() {
            result = result.replacingOccurrences(of: "<\(index)>", with: value)
        }
        let url = URL(string: result)!
        UIApplication.shared.open(url)
    }
}
