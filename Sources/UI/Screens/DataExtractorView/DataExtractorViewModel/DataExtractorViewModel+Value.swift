import Foundation

extension DataExtractorViewModel {
    struct Value: Identifiable, Hashable {
        var id: String? { value }
        let value: String?
        var title: String { value ?? "Not\(String.nonBreakingSpace)selected" }
        static let notSelectedValue = Value(value: nil)

        private init(value: String?) {
            self.value = value
        }

        init(value: String) {
            self.value = value
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(value)
        }

        static func == (lhs: Value, rhs: Value) -> Bool {
            lhs.value == rhs.value
        }
    }
}
