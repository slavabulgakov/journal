@MainActor
protocol EditFieldViewModelDelegate: AnyObject {
    func addActionLink(onAdded: @escaping (ActionLinkModel) -> Void)
    func showDataExtractor(actionLink: ActionLinkModel, onExtracted: @escaping ([String: String]) -> Void)
    func delete(_ viewModel: EditFieldViewModel)
}
