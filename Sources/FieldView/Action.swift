import UIKit

protocol Action {
    var id: Int { get }
    var title: String { get }
    func execute(value: String) throws
}

struct CopyAction: Action {
    let id: Int
    var title: String { "Copy" }

    func execute(value: String) throws {
        UIPasteboard.general.string = value
    }
}

struct URLSchemeAction: Action {
    let id: Int
    var title: String { entity.name ?? "" }
    private let entity: SchemeEntity

    init(id: Int, entity: SchemeEntity) {
        self.id = id
        self.entity = entity
    }

    func execute(value: String) throws {
        let values = value.split(separator: ",")
        var result = try entity.url.unwrap()
        for (index, value) in values.enumerated() {
            result = result.replacingOccurrences(of: "<\(index)>", with: value)
        }
        let url = try URL(string: result).unwrap()
        UIApplication.shared.open(url)
    }
}
