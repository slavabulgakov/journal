import SwiftUI
import UniformTypeIdentifiers
import UIKit

final class MainListViewModel: BaseViewModel {
    let appVersion: String
    var title: String = "MainListViewModel"
    @Published var hasPasteboardContent: Bool = false
    private(set) var items = [MainListItem]()
    private let coordinator: MainListViewCoordinator
    private var showCallbacks = [UUID: () -> Void]()
    private var supportedUTTypes: [UTType] {
        let requests: [any ExternalContentRequest] = [TextRequest(), FilesRequest(), FildRequest()]
        return requests.flatMap(\.types)
    }

    @MainActor
    init(coordinator: MainListViewCoordinator) {
        self.coordinator = coordinator
        appVersion = SystemInfo().appVersion
        super.init()
        add(title: "Folders", show: coordinator.showFoldersList)
        add(title: "Action Links", show: coordinator.showActionLinks)
        add(title: "Trash", show: coordinator.showTrash)

        NotificationCenter.default.addObserver(self, selector: #selector(checkPasteboardContent), name: UIPasteboard.changedNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(checkPasteboardContent), name: UIScene.willEnterForegroundNotification, object: nil)
    }

    private func add(title: String, show: @escaping () -> Void) {
        let id = UUID()
        items.append(MainListItem(id: id, title: title))
        showCallbacks[id] = show
    }

    func tap(item: MainListItem) {
        showCallbacks[item.id]?()
    }

    @MainActor
    func importFromText() {
        coordinator.showImportContentView(EmptyExternalContent())
    }

    @MainActor
    func importFromPasteboard() {
        var externalContentItems = [UTType: ExternalContentItem]()
        let pasteboard = UIPasteboard.general
        for type in supportedUTTypes {
            switch type {
            case .text:
                if let string = pasteboard.string {
                    externalContentItems[type] = .text(string)
                }
            case .image:
                if let image = pasteboard.image {
                    externalContentItems[type] = .image(image: image, fileName: nil)
                }
            case .fild:
                if let data = pasteboard.data(forPasteboardType: type.identifier) {
                    let fileName = pasteboard.itemProviders.first?.suggestedName ?? ""
                    externalContentItems[type] = .data(data, fileName: fileName)
                }
            default: break
            }
        }
        if !externalContentItems.isEmpty {
            coordinator.showImportContentView(PrefilledExternalContent(externalContentItems))
        }
    }

    func importFromFile(_ result: Result<[URL], Error>) {
        run { () throws(JournalError) in
            var externalContentItems = [UTType: ExternalContentItem]()
            let url = try JournalError.wrap(result.get()).first.unwrap()
            let uti = try JournalError.wrap(url.secure.resourceValues(forKeys: [.contentTypeKey])).contentType.unwrap()
            if uti.conforms(to: .fild) {
                externalContentItems[.fild] = .fileURL(url)
            } else {
                externalContentItems[.fileURL] = .fileURL(url)
            }
            coordinator.showImportContentView(PrefilledExternalContent(externalContentItems))
        }
    }

    @MainActor
    @objc
    func checkPasteboardContent() {
        hasPasteboardContent = UIPasteboard.general.contains(pasteboardTypes: supportedUTTypes.map(\.identifier))
    }
}
