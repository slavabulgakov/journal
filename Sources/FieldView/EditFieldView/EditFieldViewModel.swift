import SwiftUI
import CoreData
import Combine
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
            let fetchRequest = ActionLink.makeSortedUndeletedFetchRequest()
            let entities = try self.context.fetch(fetchRequest)
            let array = [.text(.init(value: "")), .number(.init(value: "")), .note(.init(value: "")), .attachment(.init(attachment: nil))] + entities.map({ Kind.actionLink(.init(link: $0, values: [])) })
            _kinds.formUnion(Set<Kind>(array))
            return Array(_kinds)
        } ?? []
    }
    private let _delete: (EditFieldViewModel) -> Void
    private let _addActionLink: () -> AnyPublisher<ActionLinksListItem, Never>
    private var _kinds = Set<Kind>()
    private var cancellables = [AnyCancellable]()

    init(
        field: Field,
        context: NSManagedObjectContext,
        addActionLink: @escaping () -> AnyPublisher<ActionLinksListItem, Never>,
        delete: @escaping (EditFieldViewModel) -> Void
    ) throws {
        self.id = field.id
        self.title = field.title
        kind = try Kind(field.kind, context: context)
        self.context = context
        _addActionLink = addActionLink
        self._delete = delete
        super.init()
        _kinds.update(with: kind)
    }

    init(
        context: NSManagedObjectContext,
        addActionLink: @escaping () -> AnyPublisher<ActionLinksListItem, Never>,
        delete: @escaping (EditFieldViewModel) -> Void
    ) {
        self.id = UUID()
        self.title = ""
        self.kind = .text(.init(value: ""))
        self.context = context
        _addActionLink = addActionLink
        self._delete = delete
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
    
    @MainActor
    func openSettingsApp() {
        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(settingsUrl)
    }
}
