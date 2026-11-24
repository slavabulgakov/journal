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
        let transliterated = applyingTransform(
            StringTransform("Any-Latin; Latin-ASCII; Lower;"),
            reverse: false
        ) ?? ""

        return transliterated
            .replacingOccurrences(of: "[^a-z0-9]+", with: "_", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "_"))
    }
}
