@MainActor
protocol FoldersListViewCoordinator {
    func showNotes(for folder: Folder)
    func showAllNotes()
    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void)
    func back()
}

extension FoldersListViewCoordinator {
    func showFolder(_ folder: Folder?, onFinish: @escaping (Folder) -> Void) {
        log(log: "The method `\(#function)` is not supported.", type: .error)
    }
}
