import Foundation

extension DataExtractorViewModel {
    struct FoundValue: Identifiable, Hashable {
        let id = UUID()
        let value: String?
        var title: String { value ?? "Not selected" }
        static let notSelectedValue = FoundValue(value: nil)

        private init(value: String?) {
            self.value = value
        }

        init(value: String) {
            self.value = value
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(value)
        }

        static func == (lhs: FoundValue, rhs: FoundValue) -> Bool {
            lhs.value == rhs.value
        }
    }
}
