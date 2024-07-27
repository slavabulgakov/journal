final class ShareContentImplementation: ShareContent {
    let text: String

    init(items: [ShareContentItem]) {
        text = items.compactMap(\.text).joined(separator: "\n")
    }
}

private extension ShareContentItem {
    var text: String? {
        guard case .text(let string) = self else { return nil }
        return string
    }
}
