extension EditFieldViewModel.Kind {
    final class CustomFieldDefinitionValue {
        let customFieldDefinition: CustomFieldDefinition
        var values: [InputValueViewModel] {
            var updatedValues = [InputValueViewModel]()
            for variable in customFieldDefinition.actions.variables {
                let keyboard = customFieldDefinition.keyboards[variable] ?? .default
                updatedValues.append(_values.first(where: { $0.variable == variable }) ?? InputValueViewModel(variable: variable, value: "", keyboard: keyboard))
            }
            updatedValues.sort(by: { $0.variable.compare($1.variable) == .orderedAscending })
            _values = updatedValues
            return _values
        }
        private var _values: [InputValueViewModel]

        init(customFieldDefinition: CustomFieldDefinition, values: [InputValueViewModel]) {
            self.customFieldDefinition = customFieldDefinition
            _values = values
        }
    }
}
