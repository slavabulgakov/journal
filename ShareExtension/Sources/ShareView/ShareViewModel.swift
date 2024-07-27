import UIKit

@MainActor
final class ShareViewModel {
    private var loadTask: Task<Void, Never>?

    func load(_ extensionContext: NSExtensionContext?, onLoaded: @escaping @MainActor () -> Void) {
        loadTask = Task {
            guard let extensionItems = extensionContext?.inputItems as? [NSExtensionItem] else { return }
            let providers = extensionItems.flatMap({ $0.attachments ?? [] })
            await withTaskGroup(of: ShareContentItem?.self) { group in
                for key in ShareContentItem.UTI.allCases {
                    for provider in providers {
                        group.addTask {
                            do {
                                let object = try await provider.loadItem(forTypeIdentifier: key.rawValue)
                                return ShareContentItem(key, object: object)
                            } catch {
                                return nil
                            }
                        }
                    }
                }
                var items = [ShareContentItem]()
                for await item in group {
                    guard let item else { continue }
                    items.append(item)
                }
                shareContent = ShareContentImplementation(items: items)
                onLoaded()
            }
        }
    }

    deinit {
        loadTask?.cancel()
    }
}
