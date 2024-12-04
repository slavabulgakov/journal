import UIKit

@MainActor
protocol ExternalContent {
    var providers: [NSItemProvider] { get }
    func hasContentConforming<T: ExternalContentRequest>(_ request: T) -> Bool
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
        let providers = providers(for: request.types)
        let items = await load(from: providers)
        return request.makeResponse(from: items)
    }

    // https://stackoverflow.com/questions/77815582/convert-sequential-access-of-nsitemprovider-content-to-parallel-using-swift-co
    private func load(from providers: [ExternalContentType: NSItemProvider]) async -> [ExternalContentItem] {
        await withCheckedContinuation { continuation in
            load(from: providers) { result in
                continuation.resume(returning: result)
            }
        }
    }

    private func load(from providers: [ExternalContentType: NSItemProvider], completion: @MainActor @Sendable @escaping ([ExternalContentItem]) -> Void) {
        let group = DispatchGroup()
        var items = [ExternalContentItem]()
        for (type, provider) in providers {
            group.enter()
            load(from: provider, type: type) { item in
                if let item {
                    items.append(item)
                }
                group.leave()
            }
        }
        group.notify(queue: .main) {
            completion(items)
        }
    }

    private func load(from provider: NSItemProvider, type: ExternalContentType, completion: @MainActor @Sendable @escaping (ExternalContentItem?) -> Void) {
        let suggestedName = provider.suggestedName
        provider.loadItem(forTypeIdentifier: type.rawValue) { object, error in
            guard let object, error == nil else {
                DispatchQueue.main.async {
                    let error = error ?? JournalError.unexpected()
                    log(error, type: .error)
                    completion(nil)
                }
                return
            }
            let item = ExternalContentItem(type, object: object, fileName: suggestedName)
            DispatchQueue.main.async {
                completion(item)
            }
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
