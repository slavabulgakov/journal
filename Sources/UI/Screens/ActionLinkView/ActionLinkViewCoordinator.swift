final class ActionLinkViewCoordinator: BaseModalCoordinator<ActionLinkModel> {
    @MainActor
    func selectScheme(onFinish: @escaping (Scheme) -> Void) {
        presenter.present(screenFactory.makePickSchemesListView(selectScheme: onFinish))
    }

    @MainActor 
    func editScheme(_ scheme: Scheme, onFinish: @escaping () -> Void) {
        presenter.present(screenFactory.makeSchemeView(scheme, onFinish: onFinish))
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
