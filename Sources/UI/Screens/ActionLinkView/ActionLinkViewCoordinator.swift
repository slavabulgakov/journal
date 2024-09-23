final class ActionLinkViewCoordinator: BaseModalCoordinator<ActionLink> {
    @MainActor 
    func show(_ scheme: ActionLink.Scheme?, schemes: [ActionLink.Scheme], onFinish: @escaping ([ActionLink.Scheme]) -> Void) {
        presenter.present(screenFactory.makeSchemeView(scheme, schemes: schemes, onFinish: onFinish))
    }

    func editRegex(_ regex: String?, regexes: [String], onChanged: @escaping ([String]) -> Void) {
        presenter.present(screenFactory.makeRegexView(regex: regex, regexes: regexes, onChanged: onChanged))
    }

    func showTransformationsView(
        variablesTransformations: [ActionLink.VariableTransformations],
        onVariablesTransformationsChange: @escaping ([ActionLink.VariableTransformations]) -> Void
    ) {
        let vc = screenFactory.makeTransformationsView(
            variablesTransformations: variablesTransformations,
            onVariablesTransformationsChange: onVariablesTransformationsChange
        )
        presenter.show(vc)
    }
}
