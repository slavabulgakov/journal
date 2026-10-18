import Foundation

struct ListViewSupplementaryItem {
    let id: String
    let title: LocalizedStringResource
    let systemImage: String
    let onTap: () -> Void

    static func makeFolderHeader(id: String, title: LocalizedStringResource, onTap: @escaping () -> Void) -> Self {
        ListViewSupplementaryItem(id: id, title: title, systemImage: "folder", onTap: onTap)
    }
}
