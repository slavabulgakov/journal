import UIKit

final class ShareContentImplementation: ShareContent, @unchecked Sendable {
    private struct State {
        var text = ""
        var fileURLs = [URL]()
        var images = [UIImage]()
        var loadTask: Task<Void, Never>?
    }
    private var state: ManagedCriticalState<State> = ManagedCriticalState(State())
    var text: String { state.state.text }
    var fileURLs: [URL] { state.state.fileURLs }
    var images: [UIImage] { state.state.images }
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

                state.withLock { [items] state in
                    state.text = items.compactMap(\.text).joined(separator: "\n")
                    state.fileURLs = items.compactMap(\.fileURL)
                    state.images = items.compactMap(\.image)
                }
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
