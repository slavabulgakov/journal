import UIKit

protocol Action {
    var id: UUID { get }
    var title: String { get }
    @MainActor
    func execute() throws
}

struct CopyAction: Action {
    let id = UUID()
    let title: String = "Copy"
    private let value: String
    
    init(value: String) {
        self.value = value
    }

    func execute() throws {
        UIPasteboard.general.string = value
    }
}

struct URLSchemeAction: Action {
    let id = UUID()
    var title: String { entity.name }
    private let entity: Scheme
    private let variableValues: [String: String]

    init(entity: Scheme, variableValues: [String: String]) {
        self.entity = entity
        self.variableValues = variableValues
    }

    func execute() throws {
        var result = entity.urlPattern
        for (variable, value) in variableValues {
            result = result.replacingOccurrences(of: "<\(variable)>", with: value)
        }
        let url = try URL(string: result).unwrap()
        UIApplication.shared.open(url)
    }
}

struct AttachmentShowAction: Action {
    let id = UUID()
    let title: String = "Show"
    private let attachment: Attachment
    private let showFile: (URL) -> Void

    init(attachment: Attachment, showFile: @escaping (URL) -> Void) {
        self.attachment = attachment
        self.showFile = showFile
    }
    
    func execute() throws {
        let directoryPath = NSTemporaryDirectory() + "\(attachment.id)/"
        let filePath = directoryPath + attachment.fileName
        let url = URL(fileURLWithPath: filePath)
        if !FileManager.default.fileExists(atPath: filePath) {
            // надо бы изучить вопрос какой способ выбрать
//            FileManager.default.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            try FileManager.default.createDirectory(atPath: directoryPath, withIntermediateDirectories: true)
            if !FileManager.default.fileExists(atPath: filePath) {
                try attachment.data.write(to: url, options: .noFileProtection)
            }
        }
        showFile(url)
    }
}
