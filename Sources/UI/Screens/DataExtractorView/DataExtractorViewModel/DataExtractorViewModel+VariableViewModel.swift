import Foundation

extension DataExtractorViewModel {
    final class VariableViewModel: Identifiable, Hashable, ObservableObject {
        let variable: String
        var id: String { variable }
        var allValues: [Value] {
            [.notSelectedValue] + values.sorted(by: { $0.title.compare($1.title) == .orderedAscending })
        }
        @Published var values = Set<Value>()
        @Published var selectedValue = Value.notSelectedValue

        init(variable: String) {
            self.variable = variable
        }

        func append(values: [String]) {
            for value in values {
                self.values.insert(Value(value: value))
            }
            if selectedValue == .notSelectedValue, let value = allValues[safe: 1] {
                selectedValue = value
            }
        }

        func resetValues() {
            selectedValue = .notSelectedValue
            values.removeAll()
        }

        func resetSelectedValueIfNeeded() {
            if selectedValue != .notSelectedValue && !values.contains(selectedValue) {
                selectedValue = .notSelectedValue
            }
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(variable)
        }

        static func == (lhs: VariableViewModel, rhs: VariableViewModel) -> Bool {
            lhs.variable == rhs.variable
        }
    }
}
