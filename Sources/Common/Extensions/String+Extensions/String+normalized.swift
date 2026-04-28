import Foundation

extension String {
    /*
     Excerpt From
     Core Data
     Florian Kugler
     This material may be protected by copyright.

     Добавил для нормализации атрибута CustomFieldDefinition.name для связи между CustomFieldDefinition и
     Field.Kind.customFieldDefinition.
     */
    var normalized: String {
        let transformed = applyingTransform(StringTransform("Any-Latin; Latin-ASCII; Lower;"), reverse: false)
        return transformed as String? ?? ""
    }
}
