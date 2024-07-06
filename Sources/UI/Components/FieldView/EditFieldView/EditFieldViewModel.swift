import SwiftUI
import CoreData
import PhotosUI

final class EditFieldViewModel: BaseViewModel, Identifiable {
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
    var isFillVariablesButtonShown: Bool {
        if case .actionLink(let link) = kind {
            let regexes = Set(link.link.regexes.flatMap(\.namedCapturingGroup))
            let schemes = link.link.schemes.flatMap(\.urlPattern.variables)
            return regexes.intersection(schemes).count > 0
        } else {
            return false
        }
    }
    private var _kinds = Set<Kind>()
    private weak var delegate: EditFieldViewModelDelegate?

    init(
        field: Field,
        context: NSManagedObjectContext,
        delegate: EditFieldViewModelDelegate
    ) throws {
        self.id = field.id
        self.title = field.title
        kind = try Kind(field.kind, context: context)
        self.context = context
        self.delegate = delegate
        super.init()
        _kinds.update(with: kind)
    }

    init(context: NSManagedObjectContext, delegate: EditFieldViewModelDelegate) {
        self.id = UUID()
        self.title = ""
        kind = .text(.init(value: ""))
        self.context = context
        self.delegate = delegate
        super.init()
    }

    func fillVariables() {
        guard case .actionLink(let actionLinkValue) = kind else { return }
        let requiredVariables = actionLinkValue.values.map(\.variable)
        delegate?.showDataExtractor(regexes: actionLinkValue.link.regexes, requiredVariables: requiredVariables, onExtracted: { result in
            for (variable, value) in result {
                actionLinkValue.values.first(where: { $0.variable == variable })?.value = value
            }
        })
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
        run {
            guard case .attachment(let value) = kind else { throw JournalError.unexpected()}
            let urls = try annotateError(result.get())
            let url = try urls.first.unwrap()
            let data = try annotateError(Data(contentsOf: url))
            if let attachment = value.value {
                context.delete(attachment)
            }
            value.value = Attachment.insert(context: context, data: data, fileName: url.lastPathComponent)
        }
    }
    
    func addAttachmentIfNeeded(from result: Result<PhotoData, Error>) {
        run {
            guard case .attachment(let value) = kind else { throw JournalError.unexpected() }
            let photoData = try annotateError(result.get())
            if let attachment = value.value {
                context.delete(attachment)
            }
            value.value = Attachment.insert(context: context, data: photoData.data, fileName: photoData.fileName)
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
    
    @MainActor
    func openSettingsApp() {
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(settingsUrl)
    }
}
