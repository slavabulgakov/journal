import Foundation

final class ShareExternalContent: ExternalContent {
    private let providers: [NSItemProvider]

    init(_ extensionContext: NSExtensionContext?) {
        let extensionItems = (extensionContext?.inputItems as? [NSExtensionItem]) ?? []
        providers = extensionItems.flatMap({ $0.attachments ?? [] })
        assert(!providers.isEmpty)
    }

    func hasContentConforming<T: ExternalContentRequest>(to request: T) -> Bool {
            var result = false
            for type in request.types {
                result = result || !providers(for: type).isEmpty
            }
            for type in request.excludedTypes {
                result = result && providers(for: type).isEmpty
            }
            return result
        }

    func load<T: ExternalContentRequest>(_ request: T) async throws(JournalError) -> T.Response {
        let providers = providers(for: request.types)
        let items = try await load(from: providers)
        return try request.makeResponse(from: items)
    }

    // https://stackoverflow.com/questions/77815582/convert-sequential-access-of-nsitemprovider-content-to-parallel-using-swift-co
    private func load(from providers: [ExternalContentType: [NSItemProvider]]) async throws(JournalError) -> [ExternalContentItem] {
        let result = await withCheckedContinuation { continuation in
            load(from: providers) { result in
                continuation.resume(returning: result)
            }
        }
        return try result.get()
    }

    private func load(from typeProviders: [ExternalContentType: [NSItemProvider]], completion: @MainActor @Sendable @escaping (Result<[ExternalContentItem], JournalError>) -> Void) {
        let group = DispatchGroup()
        var items = [Result<ExternalContentItem, JournalError>]()
        for (type, providers) in typeProviders {
            for provider in providers {
                group.enter()
                load(from: provider, type: type) { item in
                    items.append(item)
                    group.leave()
                }
            }
        }
        group.notify(queue: .main) {
            var result = [ExternalContentItem]()
            for item in items {
                switch item {
                case .success(let value):
                    result.append(value)
                case .failure(let error):
                    completion(.failure(error))
                    return
                }
            }
            completion(.success(result))
        }
    }

    private func load(from provider: NSItemProvider, type: ExternalContentType, completion: @MainActor @Sendable @escaping (Result<ExternalContentItem, JournalError>) -> Void) {
        let suggestedName = provider.suggestedName
        provider.loadItem(forTypeIdentifier: type.rawValue) { object, error in
            guard let object, error == nil else {
                DispatchQueue.main.async {
                    let journalError: JournalError
                    if let error {
                        journalError = .unexpected(originalError: error)
                    } else {
                        journalError = .unexpected()
                    }
                    completion(.failure(journalError))
                }
                return
            }
            let item = Result(catching: { () throws(JournalError) in try ExternalContentItem(type, object: object, fileName: suggestedName) })
            DispatchQueue.main.async {
                completion(item)
            }
        }
    }

    private func providers(for types: [ExternalContentType]) -> [ExternalContentType: [NSItemProvider]] {
        var result = [ExternalContentType: [NSItemProvider]]()
        for type in types {
            let provider = providers(for: type)
            if !provider.isEmpty {
                result[type] = provider
            }
        }
        return result
    }

    private func providers(for type: ExternalContentType) -> [NSItemProvider] {
        var result = [NSItemProvider]()
        for provider in providers {
            if provider.hasItemConformingToTypeIdentifier(type.rawValue) {
                result.append(provider)
            }
        }
        return result
    }
}
