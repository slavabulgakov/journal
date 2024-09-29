extension EditFieldViewModel.Kind {
    final class ActionLinkValue {
        let link: ActionLink
        var values: [InputValueViewModel] {
            var result = [InputValueViewModel]()
            for variable in link.schemes.variables {
                result.append(_values.first(where: { $0.variable == variable }) ?? InputValueViewModel(variable: variable, value: ""))
            }
            result.sort(by: { $0.variable.compare($1.variable) == .orderedAscending })
            _values = result
            return _values
        }
        private var _values: [InputValueViewModel]

        init(link: ActionLink, values: [InputValueViewModel]) {
            self.link = link
            _values = values
        }
    }
}
