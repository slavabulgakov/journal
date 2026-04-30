struct ListViewSupplementaryItem {
    let id: String
    let title: String
    let systemImage: String
    let onTap: () -> Void

    static func makeFolderHeader(id: String, title: String, onTap: @escaping () -> Void) -> Self {
        ListViewSupplementaryItem(id: id, title: title, systemImage: "folder", onTap: onTap)
    }
}
