import UIKit

final class ShareContentImplementation: ShareContent {
    private(set) var text = ""
    private(set) var fileURLs = [URL]()
    private(set) var images = [UIImage]()
    private var loadTask: Task<Void, Never>?

    private func load(_ items: [ShareContentItem]) {
        text = items.compactMap(\.text).joined(separator: "\n")
        fileURLs = items.compactMap(\.fileURL)
        images = items.compactMap(\.image)
    }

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

                do {
                    try await Task.sleep(nanoseconds: 5 * NSEC_PER_SEC)
                } catch {
                    return
                }

                load(items)
                onLoaded()
            }
        }
    }

    func stopLoading() {
        loadTask?.cancel()
        loadTask = nil
    }
}

private extension ShareContentItem {
    var text: String? {
        switch self {
        case .text(let string):
            return string
        case .url(let url):
            return url.absoluteString
        case .file, .image:
            return nil
        }
    }

    var fileURL: URL? {
        switch self {
        case .file(let url):
            return url
        case .url, .text, .image:
            return nil
        }
    }

    var image: UIImage? {
        switch self {
        case .image(let image):
            return image
        case .url, .file, .text:
            return nil
        }
    }
}
