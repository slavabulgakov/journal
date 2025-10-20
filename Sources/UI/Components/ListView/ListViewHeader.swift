struct ListViewHeader {
    let title: String
    let systemImage: String
    let onTap: () -> Void

    static func makeFolderHeader(title: String, onTap: @escaping () -> Void) -> Self {
        ListViewHeader(title: title, systemImage: "folder", onTap: onTap)
    }
}
