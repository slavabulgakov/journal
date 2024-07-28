import SwiftUI
import CoreData
import PhotosUI

enum FilesData {
    case images([UIImage])
    case urls([URL])
    case data(Data, fileName: String)
}

final class EditFieldViewModel: BaseViewModel, Identifiable {
    let shareContent: ShareContent?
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
        shareContent: ShareContent?,
        field: Field,
        context: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) throws {
        self.shareContent = shareContent
        self.id = field.id
        self.title = field.title
        kind = try Kind(field.kind, context: context)
        self.context = context
        self.delegate = delegate
        super.init()
        _kinds.update(with: kind)
    }

    init(shareContent: ShareContent?, context: NSManagedObjectContext, delegate: EditFieldViewModelDelegate) {
        self.shareContent = shareContent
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

    func addAttachmentIfNeeded(from result: Result<[URL], Error>) {
        addAttachmentIfNeeded(from: result.map({ .urls($0) }))
    }

    func addAttachmentIfNeeded(from result: Result<FilesData, Error>) {
        run {
            guard case .attachment(let value) = kind else { throw JournalError.unexpected()}
            let result = try annotateError(result.get())
            let data: Data
            let fileName: String
            switch result {
            case .images(let images):
                let image = try images.first.unwrap()
                data = try image.jpegData(compressionQuality: 0.9).unwrap()
                fileName = UUID().uuidString + ".jpg"
            case .urls(let urls):
                let url = try urls.first.unwrap()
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

    func isPasteButtonShown(for link: Kind.ActionLinkValue) -> Bool {
        let regexes = Set(link.link.regexes.flatMap(\.namedCapturingGroup))
        let schemes = link.link.schemes.flatMap(\.urlPattern.variables)
        return regexes.intersection(schemes).count > 0
    }

    func showDataExtractor(for actionLinkValue: Kind.ActionLinkValue) {
        delegate?.showDataExtractor(actionLink: actionLinkValue.link, onExtracted: { result in
            for (variable, value) in result {
                actionLinkValue.values.first(where: { $0.variable == variable })?.value = value
            }
        })
    }
}
