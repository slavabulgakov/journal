struct ListViewSupplementaryItem {
    let title: String
    let systemImage: String
    let onTap: () -> Void

    static func makeFolderHeader(title: String, onTap: @escaping () -> Void) -> Self {
        ListViewSupplementaryItem(title: title, systemImage: "folder", onTap: onTap)
    }
}
