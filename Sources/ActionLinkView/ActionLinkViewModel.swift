import CoreData
import UIKit
import Combine

final class ActionLinkViewModel: BaseViewModel, EntityListener {
    let isEditMode: Bool
    let selectScheme: () -> AnyPublisher<SchemeListItem, Never>
    let onAdded: (ActionLinksListItem) -> Void
    let dismiss: (@escaping () -> Void) -> Void
    @Published var schemes = [SchemeListItem]() {
        didSet {
            checkIsSaved()
        }
    }
    @Published var title: String {
        didSet {
            checkIsSaved()
        }
    }
    @Published var isSaved = true
    @Published var keyboardPickers: [KeyboardPickerViewModel]
    private let coreData: CoreData
    private let editScheme: (SchemeListItem) -> AnyPublisher<Void, Never>
    private var context: NSManagedObjectContext { coreData.viewContext }
    private var entity: ActionLink?
    private var cancellables = [AnyCancellable]()
    private var dataSource: DataSource<Scheme, SchemeListItem>?
    private var savedSchemes = [SchemeListItem]() {
        didSet {
            checkIsSaved()
        }
    }
    private var savedTitle: String {
        entity?.name ?? ""
    }
    private var savedKeyboards: [UIKeyboardType] {
        entity?.keyboards ?? []
    }

    @MainActor
    init(coreData: CoreData,
         item: ActionLinksListItem?,
         isEditMode: Bool,
         selectScheme: @escaping () -> AnyPublisher<SchemeListItem, Never>,
         editScheme: @escaping (SchemeListItem) -> AnyPublisher<Void, Never>,
         dismiss: @escaping (@escaping () -> Void) -> Void,
         onAdded: @escaping (ActionLinksListItem) -> Void) {
        title = item?.entity.name ?? ""
        self.entity = item?.entity
        self.isEditMode = isEditMode
        self.coreData = coreData
        self.selectScheme = selectScheme
        self.editScheme = editScheme
        self.dismiss = dismiss
        self.onAdded = onAdded
        if let entity = entity {
            let fetchRequest = Scheme.makeSortedUndeletedFetchRequest(format: "ANY actionLinks.id == %@", args: entity.id as CVarArg)
            dataSource = DataSource(context: coreData.viewContext, fetchRequest: fetchRequest, map: SchemeListItem.init)
        }
        keyboardPickers = entity?.keyboards.enumerated().map(KeyboardPickerViewModel.init) ?? []
        super.init()
        coreData.add(listener: self).store(in: &cancellables)
        dataSource?.$items.sink(receiveValue: { [weak self] items in
            guard let self = self else { return }
            self.schemes = items
            self.savedSchemes = items
        }).store(in: &cancellables)
        $keyboardPickers.flatMap({ keyboards in
            Publishers
                .MergeMany(keyboards.map(\.objectWillChange))
                .receive(on: DispatchQueue.main)
        }).sink(receiveValue: { [weak self] _ in
            self?.checkIsSaved()
        }).store(in: &cancellables)
        $schemes.dropFirst().sink(receiveValue: { [weak self] schemes in
            guard let self else { return }
            self.keyboardPickers = (0 ..< schemes.map(\.entity).maxNodesCount).map({
                self.keyboardPickers[safe: $0] ?? KeyboardPickerViewModel(valueNumber: $0, keyboard: .default)
            })
        }).store(in: &cancellables)
    }

    func fetch() {
        log()
        run {
            try dataSource?.fetch()
        }
    }

    func saveButtonTap() {
        run {
            if title.isEmpty {
                throw JournalError.unexpected(localizedDescription: "Title cannot be empty")
            }
            let entity = entity ?? ActionLink.insert(into: context)
            entity.name = title
            entity.removeAllSchemes()
            for scheme in schemes {
                entity.insert(scheme.entity)
            }
            entity.keyboards = keyboardPickers.map(\.keyboard)
            self.entity = entity
            if context.hasChanges {
                try context.save()
            }
            checkIsSaved()
            onAdded(ActionLinksListItem(entity: entity))
        }
    }

    func cancel() {
        dismiss({})
    }

    func addScheme() {
        selectScheme().sink(receiveValue: { schemeViewModel in
            if !self.schemes.contains(where: { $0.id == schemeViewModel.id }) {
                self.schemes.append(SchemeListItem(entity: schemeViewModel.entity))
            }
        }).store(in: &cancellables)
    }

    private func checkIsSaved() {
        isSaved = (savedTitle == title && Set(schemes) == Set(savedSchemes) && keyboardPickers.map(\.keyboard) == savedKeyboards) || title.isEmpty
    }

    func deleteScheme(item: SchemeListItem) {
        schemes.removeAll(where: { $0 == item })
    }

    func edit(item: SchemeListItem) {
        editScheme(item).sink { [weak self] in
            self?.fetch()
        }.store(in: &cancellables)
    }
    
    func updated(_ entity: ActionLink) {
        guard entity.objectID == self.entity?.objectID else { return }
        self.entity = entity
        title = entity.name
        log(log: "entity.name: \(entity.name)")
    }
    
    func deleted(_ entity: ActionLink) {
        NotificationCenter.default.post(name: .displayableEntityHasBeenDeleted, object: nil)
    }
}
