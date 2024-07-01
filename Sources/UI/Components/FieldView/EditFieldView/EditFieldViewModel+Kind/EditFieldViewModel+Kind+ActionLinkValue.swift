extension EditFieldViewModel.Kind {
    final class ActionLinkValue {
        let link: ActionLink
        var values: [Value] {
            var result = [Value]()
            for variable in link.schemes.variables {
                result.append(_values.first(where: { $0.variable == variable }) ?? Value(variable: variable, value: ""))
            }
            _values = result
            return _values
        }
        private var _values: [Value]

        init(link: ActionLink, values: [Value]) {
            self.link = link
            _values = values
        }
    }
}
