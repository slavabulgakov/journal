import Foundation

extension DataExtractorViewModel {
    final class FoundField: Identifiable, Hashable, ObservableObject {
        var id: String { name }
        let name: String
        var allValues: [FoundValue] {
            [.notSelectedValue] + foundValues.sorted(by: { $0.title.compare($1.title) == .orderedAscending })
        }
        @Published var foundValues = Set<FoundValue>()
        @Published var selectedValue: FoundValue = .notSelectedValue

        init(name: String) {
            self.name = name
        }

        func append(values: [String]) {
            for value in values {
                foundValues.insert(FoundValue(value: value))
            }
        }

        func resetFoundValues() {
            foundValues.removeAll()
        }

        func resetSelectedValueIfNeeded() {
            if selectedValue != .notSelectedValue && !foundValues.contains(selectedValue) {
                selectedValue = .notSelectedValue
            }
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(name)
        }

        static func == (lhs: FoundField, rhs: FoundField) -> Bool {
            lhs.name == rhs.name
        }
    }
}
