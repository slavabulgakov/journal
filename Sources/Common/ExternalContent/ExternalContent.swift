import UIKit

protocol ExternalContent {
    var providers: [NSItemProvider] { get }
    func hasContentConforming<T: ExternalContentRequest>(_ request: T) -> Bool
    @MainActor
    func load<T: ExternalContentRequest>(_ request: T) async -> T.Response
}

extension ExternalContent {
    func hasContentConforming<T: ExternalContentRequest>(_ request: T) -> Bool {
        var result = false
        for type in request.types {
            result = result || provider(for: type) != nil
        }
        for type in request.excludedTypes {
            result = result && provider(for: type) == nil
        }
        return result
    }

    func load<T: ExternalContentRequest>(_ request: T) async -> T.Response {
        await withTaskGroup(of: ExternalContentItem?.self) { group in
            let providers = providers(for: request.types)
            for (type, provider) in providers {
                group.addTask {
                    do {
                        let object = try await provider.loadItem(forTypeIdentifier: type.rawValue)
                        return ExternalContentItem(type, object: object, fileName: provider.suggestedName)
                    } catch {
                        log(error, type: .error)
                        return nil
                    }
                }
            }
            var items = [ExternalContentItem]()
            for await item in group {
                guard let item else { continue }
                items.append(item)
            }

            return request.makeResponse(from: items)
        }
    }

    private func providers(for types: [ExternalContentType]) -> [ExternalContentType: NSItemProvider] {
        var result = [ExternalContentType: NSItemProvider]()
        for type in types {
            if let provider = provider(for: type) {
                result[type] = provider
            }
        }
        return result
    }

    private func provider(for type: ExternalContentType) -> NSItemProvider? {
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(type.rawValue) {
                return provider
            }
        }
        return nil
    }
}
