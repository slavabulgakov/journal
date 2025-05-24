import Foundation

final class ShareExternalContent: ExternalContent {
    let providers: [NSItemProvider]

    init(_ extensionContext: NSExtensionContext?) {
        let extensionItems = (extensionContext?.inputItems as? [NSExtensionItem]) ?? []
        providers = extensionItems.flatMap({ $0.attachments ?? [] })
        assert(!providers.isEmpty)
    }
}
