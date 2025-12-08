import Foundation

extension String {
    /*
     Excerpt From
     Core Data
     Florian Kugler
     This material may be protected by copyright.

     Добавил для нормализции аттрибута ActionLink.name для связи между ActionLink и
     Field.Kind.actionLink.
     */
    var normalized: String {
        let transformed = applyingTransform(StringTransform("Any-Latin; Latin-ASCII; Lower;"), reverse: false)
        return transformed as String? ?? ""
    }
}
