import SwiftUI
import CoreData
import PhotosUI

final class EditFieldViewModel: BaseViewModel, Identifiable {
    let externalContent: ExternalContent
    let context: NSManagedObjectContext
    @Published var kind: Kind
    @Published var title: String
    let id: UUID
    var color: Color {
        switch kind {
        case .text, .number, .note, .actionLink, .attachment:
            return .blue
        case .unsupported:
            return .red
        }
    }
    var kinds: [Kind] {
        run {
            let fetchRequest = ActionLink.makeDefaultFetchRequest()
            let entities = try self.context.fetch(fetchRequest)
            let array = [.text(.init(value: "")), .number(.init(value: "")), .note(.init(value: "")), .attachment(.init(attachment: nil))] + entities.map({ Kind.actionLink(.init(link: $0, values: [])) })
            _kinds.formUnion(Set<Kind>(array))
            return Array(_kinds)
        } ?? []
    }
    private var _kinds = Set<Kind>()
    private weak var delegate: EditFieldViewModelDelegate?

    init(
        externalContent: ExternalContent,
        field: Field,
        context: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) throws {
        self.externalContent = externalContent
        self.id = field.id
        self.title = field.title
        kind = try Kind(field.kind, context: context)
        self.context = context
        self.delegate = delegate
        super.init()
        _kinds.update(with: kind)
    }

    init(externalContent: ExternalContent, context: NSManagedObjectContext, delegate: EditFieldViewModelDelegate) {
        self.externalContent = externalContent
        self.id = UUID()
        self.title = ""
        kind = .text(.init(value: ""))
        self.context = context
        self.delegate = delegate
        super.init()
    }

    func delete() {
        if case .attachment(let value) = kind, let attachment = value.value {
            context.delete(attachment)
        }
        delegate?.delete(self)
    }

    func addActionLink() {
        delegate?.addActionLink(onAdded: { [weak self] entity in
            self?.kind = .actionLink(.init(link: entity, values: []))
        })
    }

    func addAttachment(_ result: Result<[URL], Error>) {
        let result = result.flatMap { urls in
            urls.first.map(AttachmentContent.fileURL).map(Result.success) ?? .failure(JournalError.unexpected())
        }
        addAttachment(result)
    }

    func addAttachment(_ result: Result<AttachmentContent, Error>) {
        run {
            let attachment = try annotateError(result.get())
            guard case .attachment(let value) = kind else { throw JournalError.unexpected()}
            let data: Data
            let fileName: String
            switch attachment {
            case .image(let image, let name):
                data = try image.jpegData(compressionQuality: 0.9).unwrap()
                fileName = name ?? UUID().uuidString + ".jpg"
            case .fileURL(let url):
                fileName = url.lastPathComponent
                data = try annotateError(Data(contentsOf: url))
            case .data(let d, let f):
                data = d
                fileName = f
            }
            if let attachment = value.value {
                context.delete(attachment)
            }
            value.value = Attachment.insert(context: context, data: data, fileName: fileName)
        }
    }
    
    func requestGalleryAuthorizationIfNeeded(onSuccess: @escaping () -> Void, onDenied: @escaping () -> Void) {
        switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
        case .authorized, .limited:
            onSuccess()
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
                switch status {
                case .authorized, .limited:
                    onSuccess()
                case .notDetermined, .restricted, .denied:
                    break
                @unknown default:
                    break
                }
            }
        case .denied, .restricted:
            onDenied()
        @unknown default:
            break
        }
    }

    var isPasteButtonShown: Bool {
        switch kind {
        case .actionLink(let link):
            return isPasteButtonShown(for: link) && externalContent.hasContentConforming(TextRequest())
        case .attachment:
            return externalContent.hasContentConforming(FilesRequest())
        case .text, .note:
            return externalContent.hasContentConforming(TextRequest())
        case .number, .unsupported:
            return false
        }
    }

    private func isPasteButtonShown(for link: Kind.ActionLinkValue) -> Bool {
        let regexes = Set(link.link.regexes.flatMap(\.namedCapturingGroup))
        let schemes = link.link.schemes.flatMap(\.urlPattern.variables)
        return regexes.intersection(schemes).count > 0
    }

    func paste() {
        Task {
            switch kind {
            case .actionLink(let actionLinkValue):
                let text = await externalContent.load(TextRequest())
                showDataExtractor(for: actionLinkValue, text: text)
            case .attachment:
                let content = await externalContent.load(FilesRequest())
                addAttachment(content.map(Result.success) ?? .failure(JournalError.unexpected()))
            case .text(let valueViewMode), .note(let valueViewMode):
                valueViewMode.value = await externalContent.load(TextRequest())
            case .number, .unsupported:
                return
            }
        }
    }

    private func showDataExtractor(for actionLinkValue: Kind.ActionLinkValue, text: String) {
        delegate?.showDataExtractor(actionLink: actionLinkValue.link, text: text, onExtracted: { result in
            for (variable, value) in result {
                actionLinkValue.values.first(where: { $0.variable == variable })?.value = value
            }
        })
    }
}
