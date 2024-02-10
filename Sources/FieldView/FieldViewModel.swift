import SwiftUI
import CoreData
import Combine
import PhotosUI

final class FieldViewModel: BaseViewModel, Identifiable {
    let context: NSManagedObjectContext
    @Published var kind: FullKind {
        didSet {
//            updateNumberOfValuesIfNeeded()
        }
    }
    @Published var title: String
    var id: UUID
    var actions: [Action] {
        var actions = [Action]()
        switch kind {
        case .text(let value), .number(let value), .note(let value):
            actions.append(CopyAction(value: value.value))
        case .custom(let customFieldEntity, let values):
            let x = customFieldEntity
                .schemes
                .enumerated()
                .map({ id, element in URLSchemeAction(entity: element, values: values.map(\.value)) })
            actions.append(contentsOf: x)
            actions.append(CopyAction(value: values.map(\.value).joined(separator: ", ")))
        case .attachment(let value):
            if let attachment = value.value {
                actions.append(AttachmentShowAction(attachment: attachment, showFile: showFile))
            }
        case .undefined:
            break
        }
        return actions
    }
    var isEmpty: Bool {
        switch kind {
        case .text(let value), .number(let value), .note(let value):
            return value.value.isEmpty
        case .custom(_, let values):
            return values.isEmpty
        case .attachment(let value):
            return value.value == nil
        case .undefined:
            return true
        }
    }
    var color: Color {
        switch kind {
        case .text, .number, .note, .custom, .attachment:
            return .blue
        case .undefined:
            return .red
        }
    }
    var kinds: [FullKind] {
        run {
            let fetchRequest = Field.makeSortedUndeletedFetchRequest()
            let entities = try self.context.fetch(fetchRequest)
            let array = [.text(.init(value: "")), .number(.init(value: "")), .note(.init(value: "")), .attachment(.init(attachment: nil))] + entities.map({ FullKind.custom(link: $0, values: []) })
            _kinds.formUnion(Set<FullKind>(array))
            return Array(_kinds)
        } ?? []
    }
    private var _kinds = Set<FullKind>()
    private var slotsNumberForValues: Int {
        switch kind {
        case .text, .number, .note, .undefined, .attachment:
            return 0
        case .custom(let field, _):
            return field.maxNodesCount
        }
    }
    private let _delete: (FieldViewModel) -> Void
    private let _addCustomField: () -> AnyPublisher<CustomFieldsListItem, Never>
    private let showFile: (URL) -> Void
    private var cancellables = [AnyCancellable]()

    init(
        field: FieldDTO,
        context: NSManagedObjectContext,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>,
        delete: @escaping (FieldViewModel) -> Void,
        showFile: @escaping (URL) -> Void
    ) throws {
        self.id = field.id
        self.title = field.title
        kind = try FullKind(field.kind, context: context)
        self.context = context
        _addCustomField = addCustomField
        self._delete = delete
        self.showFile = showFile
        super.init()
        _kinds.update(with: kind)
    }

    init(
        context: NSManagedObjectContext,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>,
        delete: @escaping (FieldViewModel) -> Void,
        showFile: @escaping (URL) -> Void
    ) {
        self.id = UUID()
        self.title = ""
        self.kind = .text(.init(value: ""))
//        self.values = []
        self.context = context
        _addCustomField = addCustomField
        self._delete = delete
        self.showFile = showFile
    }

    func delete() {
        if case .attachment(let value) = kind, let attachment = value.value {
            context.delete(attachment)
        }
        _delete(self)
    }

    func addCustomField() {
        _addCustomField().sink { [weak self] item in
            self?.kind = .custom(link: item.entity, values: [])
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

//    private func updateNumberOfValuesIfNeeded() {
//        guard values.count != slotsNumberForValues else { return }
//        if values.count < slotsNumberForValues {
//            values.append(contentsOf: (0 ..< slotsNumberForValues - values.count).map({ _ in Value(text: "") }))
//        } else {
//            let index = values.lastIndex(where: { !$0.text.isEmpty }) ?? 0
//            values.removeLast(values.count - max(slotsNumberForValues, index + 1))
//        }
//    }
}
