@MainActor
protocol EditFieldViewModelDelegate: AnyObject {
    func addActionLink(onAdded: @escaping (ActionLink) -> Void)
    func showDataExtractor(actionLink: ActionLink, text: String, onExtracted: @escaping ([String : String]) -> Void)
    func delete(_ viewModel: EditFieldViewModel)
}
