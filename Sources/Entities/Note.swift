import CoreData

final class Note: NSManagedObject, Managed, Duplicatable, Deletable {
    @NSManaged fileprivate(set) var deduplicated: Date?
    @NSManaged fileprivate(set) var deletedByUser: Date?
    @NSManaged fileprivate(set) var created: Date
    @NSManaged fileprivate(set) var data: Data
    @NSManaged fileprivate(set) var title: String
    @NSManaged fileprivate(set) var id: UUID
    @NSManaged fileprivate(set) var templateForFolders: Set<Folder>
    @NSManaged fileprivate(set) var tokens: Set<Token>
    @NSManaged fileprivate(set) var folder: Folder?
    @NSManaged fileprivate(set) var content: String

    static func insert(context: NSManagedObjectContext, folder: Folder?) -> Note {
        let object = Note(context: context)
        object.id = UUID()
        object.created = .now
        object.folder = folder
        return object
    }

    func change(title: String, data: Data, context: NSManagedObjectContext) throws {
        self.title = title
        self.data = data
        let fields = try JSONDecoder().decode([Field].self, from: data)
        content = makeContent(title: title, fields: fields)
        let tokens = findOrCreateTokens(title: title, fields: fields, context: context)
        change(tokens: tokens, context: context)
    }

    static var defaultSortDescriptors: [NSSortDescriptor] {
        [
            NSSortDescriptor(key: #keyPath(created), ascending: false),
        ]
    }
    
    func reconnectRelationships(to winner: Note) {
        if let folder, folder.notes.contains(self) {
            folder.remove(self)
            folder.insert(winner)
        }
    }
    
    func updateCreated(_ date: Date) {
        created = date
    }
    
    func markAsDeduplicated() {
        deduplicated = .now
    }

    func markAsDeletedByUser() {
        deletedByUser = .now
    }

    func recoverUserDeletion() {
        deletedByUser = nil
    }

    func remove(_ folder: Folder) {
        templateForFolders.remove(folder)
    }

    func insert(_ folder: Folder) {
        templateForFolders.insert(folder)
    }

    func remove(_ token: Token) {
        tokens.remove(token)
    }

    func insert(_ token: Token) {
        tokens.insert(token)
    }

    func changeFolder(to folder: Folder) {
        self.folder = folder
    }
}

// MARK: - Content
private extension Note {
    private func makeContent(title: String, fields: [Field]) -> String {
        let fieldsContent = fields.map({
            "\($0.title): \(makeContent(from: $0.kind).joined(separator: ", "))"
        })
        .joined(separator: "\n")
        return "\(title)\n\(fieldsContent)"
    }

    private func makeContent(from kind: Field.Kind) -> [String] {
        switch kind {
        case .text(let string), .number(let string), .note(let string):
            [string]
        case .actionLink(_, let variableValues):
            variableValues.map { variable, value in "\(variable): \(value)" }
        case .attachment(let attachment):
            [attachment?.fileName ?? ""]
        case .unsupported:
            [""]
        }
    }
}

// MARK: - Tokens
private extension Note {
    private func change(tokens: [Token], context: NSManagedObjectContext) {
        let unusedTokens = self.tokens.subtracting(tokens)
        for token in unusedTokens where token.notes.count == 1 {
            managedObjectContext?.delete(token)
        }
        self.tokens.removeAll()
        tokens.forEach(insert)
    }

    private func findOrCreateTokens(title: String, fields: [Field], context: NSManagedObjectContext) -> [Token] {
        makeWords(title: title, fields: fields).map({
            Token.findOrCreate(word: $0, context: context)
        })
    }

    private func makeWords(title: String, fields: [Field]) -> Set<String> {
        Set(makeWords(from: title) + fields.flatMap({ makeWords(from: $0.title) + makeWords(from: $0.kind) }))
    }

    private func makeWords(from kind: Field.Kind) -> [String] {
        switch kind {
        case .text(let string), .number(let string), .note(let string):
            makeWords(from: string)
        case .actionLink(_, let variableValues):
            variableValues.flatMap { variable, value in makeWords(from: variable) + makeWords(from: value) }
        case .attachment(let attachment):
            attachment.map({ makeWords(from: $0.fileName) }) ?? []
        case .unsupported:
            [""]
        }
    }

    private func makeWords(from string: String) -> [String] {
        string.components(separatedBy: [",", ".", " ", "-"])
            .filter({ !$0.isEmpty })
            .map(\.localizedLowercase)
            .map({ $0.trimmingCharacters(in: .whitespacesAndNewlines) })
    }
}
