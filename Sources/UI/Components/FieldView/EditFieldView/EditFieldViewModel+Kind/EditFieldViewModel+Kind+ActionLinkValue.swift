extension EditFieldViewModel.Kind {
    final class ActionLinkValue {
        let link: ActionLink
        var values: [InputValueViewModel] {
            var updatedValues = [InputValueViewModel]()
            for variable in link.schemes.variables {
                let keyboard = link.keyboards[variable] ?? .default
                updatedValues.append(_values.first(where: { $0.variable == variable }) ?? InputValueViewModel(variable: variable, value: "", keyboard: keyboard))
            }
            updatedValues.sort(by: { $0.variable.compare($1.variable) == .orderedAscending })
            _values = updatedValues
            return _values
        }
        private var _values: [InputValueViewModel]

        init(link: ActionLink, values: [InputValueViewModel]) {
            self.link = link
            _values = values
        }
    }
}
