import Foundation
import SwiftUI

struct ListViewSupplementaryItem {
    let id: String
    let title: LocalizedStringResource
    let systemImage: String
    var color: Color?
    let onTap: () -> Void

    static func makeFolderHeader(id: String, title: LocalizedStringResource, onTap: @escaping () -> Void) -> Self {
        ListViewSupplementaryItem(id: id, title: title, systemImage: "folder", onTap: onTap)
    }
}
