extension EditFieldViewModel.Kind {
    final class ActionLinkValue {
        let link: ActionLink
        var values: [Value] {
            let maxNodesCount = link.orderedSchemes.maxNodesCount
            guard _values.count != maxNodesCount else { return _values }
            if _values.count < maxNodesCount {
                _values.append(contentsOf: (0 ..< maxNodesCount - _values.count).map({ _ in Value(value: "") }))
            } else {
                _values = Array(_values[0 ..< maxNodesCount])
            }
            return _values
        }
        private var _values: [Value]

        init(link: ActionLink, values: [Value]) {
            self.link = link
            _values = values
        }
    }
}
