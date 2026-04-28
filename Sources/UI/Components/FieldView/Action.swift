import UIKit

protocol Action {
    var id: String { get }
    var title: String { get }
    @MainActor
    func execute() throws(JournalError)
}

struct CopyAction: Action {
    let id = "copy"
    let title: String = "Copy"
    private let value: String
    
    init(value: String) {
        self.value = value
    }

    func execute() throws(JournalError) {
        UIPasteboard.general.string = value
    }
}

struct URLSchemeAction: Action {
    var id: String { "scheme-\(scheme.name)" }
    let title: String
    private let scheme: CustomFieldDefinition.Scheme
    private let variableValues: [String: String]

    init(_ scheme: CustomFieldDefinition.Scheme, variableValues: [String: String]) {
        title = scheme.name
        self.scheme = scheme
        self.variableValues = variableValues
    }

    func execute() throws(JournalError) {
        let result = scheme.urlPattern.replaceVariablesByValues(variableValues)
        let url = try URL(string: result).unwrap()
        UIApplication.shared.open(url)
    }
}

struct AttachmentShowAction: Action {
    let id = "show"
    let title: String = "Show"
    private let attachment: Attachment
    private let showFile: (URL) -> Void

    init(_ attachment: Attachment, showFile: @escaping (URL) -> Void) {
        self.attachment = attachment
        self.showFile = showFile
    }
    
    func execute() throws(JournalError) {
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
