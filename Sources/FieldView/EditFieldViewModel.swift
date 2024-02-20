import SwiftUI
import CoreData
import Combine
import PhotosUI

final class EditFieldViewModel: BaseViewModel, Identifiable {
    let context: NSManagedObjectContext
    @Published var kind: FullKind
    @Published var title: String
    var id: UUID
    var actions: [Action] {
        var actions = [Action]()
        switch kind {
        case .text(let value), .number(let value), .note(let value):
            actions.append(CopyAction(value: value.value))
        case .actionLink(let link):
            let x = link
                .link
                .schemes
                .enumerated()
                .map({ id, element in URLSchemeAction(entity: element, values: link.values.map(\.value)) })
            actions.append(contentsOf: x)
            actions.append(CopyAction(value: link.values.map(\.value).joined(separator: ", ")))
        case .attachment(let value):
            if let attachment = value.value {
                actions.append(AttachmentShowAction(attachment: attachment, showFile: showFile))
            }
        case .unsupported:
            break
        }
        return actions
    }
    var color: Color {
        switch kind {
        case .text, .number, .note, .actionLink, .attachment:
            return .blue
        case .unsupported:
            return .red
        }
    }
    var kinds: [FullKind] {
        run {
            let fetchRequest = ActionLink.makeSortedUndeletedFetchRequest()
            let entities = try self.context.fetch(fetchRequest)
            let array = [.text(.init(value: "")), .number(.init(value: "")), .note(.init(value: "")), .attachment(.init(attachment: nil))] + entities.map({ FullKind.actionLink(.init(link: $0, values: [])) })
            _kinds.formUnion(Set<FullKind>(array))
            return Array(_kinds)
        } ?? []
    }
    private var _kinds = Set<FullKind>()
    private let _delete: (EditFieldViewModel) -> Void
    private let _addActionLink: () -> AnyPublisher<ActionLinksListItem, Never>
    private let showFile: (URL) -> Void
    private var cancellables = [AnyCancellable]()

    init(
        field: FieldDTO,
        context: NSManagedObjectContext,
        addActionLink: @escaping () -> AnyPublisher<ActionLinksListItem, Never>,
        delete: @escaping (EditFieldViewModel) -> Void,
        showFile: @escaping (URL) -> Void
    ) throws {
        self.id = field.id
        self.title = field.title
        kind = try FullKind(field.kind, context: context)
        self.context = context
        _addActionLink = addActionLink
        self._delete = delete
        self.showFile = showFile
        super.init()
        _kinds.update(with: kind)
    }

    init(
        context: NSManagedObjectContext,
        addActionLink: @escaping () -> AnyPublisher<ActionLinksListItem, Never>,
        delete: @escaping (EditFieldViewModel) -> Void,
        showFile: @escaping (URL) -> Void
    ) {
        self.id = UUID()
        self.title = ""
        self.kind = .text(.init(value: ""))
        self.context = context
        _addActionLink = addActionLink
        self._delete = delete
        self.showFile = showFile
    }

    func delete() {
        if case .attachment(let value) = kind, let attachment = value.value {
            context.delete(attachment)
        }
        _delete(self)
    }

    func addActionLink() {
        _addActionLink().sink { [weak self] item in
            self?.kind = .actionLink(.init(link: item.entity, values: []))
        }.store(in: &cancellables)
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
    
    func openSettingsApp() {
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(settingsUrl)
    }
}
