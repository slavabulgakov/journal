@MainActor
protocol EditFieldViewModelDelegate: AnyObject {
    func showDataExtractor(actionLink: ActionLink, onExtracted: @escaping ([String : String]) -> Void)
    func delete(_ viewModel: EditFieldViewModel)
}
