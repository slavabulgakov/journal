@MainActor
protocol EditFieldViewModelDelegate: AnyObject {
    func showDataExtractor(actionLink: ActionLink, text: String, onExtracted: @escaping ([String : String]) -> Void)
    func delete(_ viewModel: EditFieldViewModel)
}
