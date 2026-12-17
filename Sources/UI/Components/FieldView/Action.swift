import UIKit

protocol Action {
    var id: String { get }
    var title: String { get }
    var executingTitle: String { get }
    var icon: String { get }
    @MainActor
    func execute() async throws(JournalError)
}

struct CopyAction: Action {
    let id = "copy"
    let title: String = String(localized: "Copy")
    var executingTitle = String(localized: "Copied")
    let icon = "document.on.document"
    private let value: String
    
    init(value: String) {
        self.value = value
    }

    func execute() async throws(JournalError) {
        UIPasteboard.general.string = value
    }
}

struct CustomAction: Action {
    var id: String { "custom-action-\(action.name)" }
    let title: String
    var executingTitle = ""
    let icon = "arrow.up.right"
    private let action: CustomFieldDefinition.Action
    private let variableValues: [String: String]

    init(_ action: CustomFieldDefinition.Action, variableValues: [String: String]) {
        title = action.name
        self.action = action
        self.variableValues = variableValues
    }

    func execute() async throws(JournalError) {
        let url = try makeURL()
        try await UIApplication.shared.journal.open(url)
    }

    func makeURL() throws(JournalError) -> URL {
        let result = action.urlTemplate.replaceVariablesByValues(variableValues)
        return try URL(string: result).unwrap()
    }
}

struct LocationShowAction: Action {
    let id = "show-location"
    let title: String = String(localized: "Show")
    var executingTitle = String(localized: "Showing...")
    let icon = "map"
    private let showMap: () -> Void

    init(showMap: @escaping () -> Void) {
        self.showMap = showMap
    }

    func execute() async throws(JournalError) {
        showMap()
    }
}

struct AttachmentShowAction: Action {
    let id = "show-attachment"
    let title: String = String(localized: "Show")
    var executingTitle = String(localized: "Showing...")
    let icon = "eye"
    private let attachmentValueFetcher: ValueFetcher<Attachment?>
    private let showFile: (URL) -> Void

    init(_ attachmentValueFetcher: ValueFetcher<Attachment?>, showFile: @escaping (URL) -> Void) {
        self.attachmentValueFetcher = attachmentValueFetcher
        self.showFile = showFile
    }
    
    func execute() async throws(JournalError) {
        let attachment = try attachmentValueFetcher.value.unwrap()
        let directoryPath = NSTemporaryDirectory() + "\(attachment.id)/"
        let filePath = directoryPath + attachment.fileName
        let url = URL(fileURLWithPath: filePath)
        if !FileManager.default.fileExists(atPath: filePath) {
            // надо бы изучить вопрос какой способ выбрать
//            FileManager.default.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            try JournalError.wrap(FileManager.default.createDirectory(atPath: directoryPath, withIntermediateDirectories: true))
            if !FileManager.default.fileExists(atPath: filePath) {
                try JournalError.wrap(attachment.data.write(to: url, options: .noFileProtection)) 
            }
        }
        showFile(url)
    }
}

struct DecoratorAction: Action {
    var action: Action
    var id: String { action.id }
    var title: String { action.title }
    var icon: String { action.icon }
    var preExecutionHandler: () -> Void
    var executingTitle: String { action.executingTitle }

    func execute() async throws(JournalError) {
        preExecutionHandler()
        try await action.execute()
    }
}
