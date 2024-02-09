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
//    @Published var values = [Value]()
//    @Published var text: String = ""
    @Published var attachment: Attachment?
    var id: UUID
    var value: String {
        guard !isEmpty else { return "Empty" }
        switch kind {
        case .text(let value), .number(let value), .note(let value):
            return value.text
        case .custom(_, let values):
            return values.map(\.text).joined(separator: ", ")
        case .attachment:
            return attachment?.fileName ?? ""
        case .undefined:
            return ""
        }
    }
    var actions: [Action] {
        var actions = [Action]()
        switch kind {
        case .text, .number, .note:
            actions.append(CopyAction(value: value))
        case .custom(let customFieldEntity, let values):
            let x = customFieldEntity
                .schemes
                .enumerated()
                .map({ id, element in URLSchemeAction(entity: element, values: values.map(\.text)) })
            actions.append(contentsOf: x)
            actions.append(CopyAction(value: value))
        case .attachment:
            if let attachment = attachment {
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
            return value.text.isEmpty
        case .custom(_, let values):
            return values.isEmpty
        case .attachment:
            return attachment == nil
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
            return [.text(.init(text: "")), .number(.init(text: "")), .note(.init(text: "")), .attachment] + entities.map({ FullKind.custom(link: $0, values: []) })
        } ?? []
    }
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
        switch field.kind {
        case .custom(_, let values):
            break
//            self.values = values.map(Value.init)
        case .number(let text), .text(let text), .note(let text):
            break
//            self.text = text
        case .attachment(let attachmentId):
            if let attachmentId = attachmentId {
                let fetchRequest = Attachment.sortedFetchRequest
                fetchRequest.predicate = NSPredicate(format: "%K == %@", #keyPath(Attachment.id), attachmentId as CVarArg)
                let entities = try context.fetch(fetchRequest)
                let attachment = entities.first
                self.attachment = attachment
            }
        }
        self.context = context
        _addCustomField = addCustomField
        self._delete = delete
        self.showFile = showFile
        super.init()
    }

    init(
        context: NSManagedObjectContext,
        addCustomField: @escaping () -> AnyPublisher<CustomFieldsListItem, Never>,
        delete: @escaping (FieldViewModel) -> Void,
        showFile: @escaping (URL) -> Void
    ) {
        self.id = UUID()
        self.title = ""
        self.kind = .text(.init(text: ""))
//        self.values = []
        self.context = context
        _addCustomField = addCustomField
        self._delete = delete
        self.showFile = showFile
    }

    func delete() {
        if let attachment = attachment {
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
            let urls = try annotateError(result.get())
            let url = try urls.first.unwrap()
            let data = try annotateError(Data(contentsOf: url))
            if let attachment = attachment {
                context.delete(attachment)
            }
            attachment = Attachment.insert(context: context, data: data, fileName: url.lastPathComponent)
        }
    }
    
    func addAttachmentIfNeeded(from result: Result<PhotoData, Error>) {
        run {
            let photoData = try annotateError(result.get())
            if let attachment = attachment {
                context.delete(attachment)
            }
            attachment = Attachment.insert(context: context, data: photoData.data, fileName: photoData.fileName)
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
