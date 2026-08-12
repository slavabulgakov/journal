import CallKit
import SwiftUI
import UniformTypeIdentifiers
import UIKit

final class SettingsScreenViewModel: BaseViewModel {
    let appVersion: String
    @Published var hasPasteboardContent: Bool = false
    @Published var cameraIsShown = false
    @Published var isCallerIDEnabled = false
    private let coordinator: SettingsScreenCoordinator
    private let analytics: AnalyticsManagerProtocol
    private var supportedUTTypes: [UTType] {
        let requests: [any ExternalContentRequest] = [TextRequest(), FilesRequest(), FildRequest()]
        return requests.flatMap(\.types)
    }
    var callerIDStatusTitle: String { isCallerIDEnabled ? "On" : "Off" }

    init(coordinator: SettingsScreenCoordinator, analytics: AnalyticsManagerProtocol) {
        self.coordinator = coordinator
        self.analytics = analytics
        appVersion = SystemInfo().appVersion
        super.init()
        analytics.track(JournalAnalyticsEvent.screenOpened(.settings))

        NotificationCenter.default.addObserver(self, selector: #selector(checkPasteboardContent), name: UIPasteboard.changedNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(checkPasteboardContent), name: UIScene.willEnterForegroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(refreshCallerIDStatus), name: UIScene.willEnterForegroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(importFromPasteboard), name: .importFromPasteboardActivated, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(importPhotoFromCamera), name: .importPhotoFromCameraActivated, object: nil)
    }

    func importFromText() {
        analytics.track(JournalAnalyticsEvent.importFromTextStarted)
        coordinator.showImportContentView(EmptyExternalContent())
    }

    @objc func importPhotoFromCamera() {
        analytics.track(JournalAnalyticsEvent.importFromCameraStarted)
        cameraIsShown = true
    }

    @objc func importFromPasteboard() {
        var externalContentItems = [UTType: ExternalContentItem]()
        let pasteboard = UIPasteboard.general
        loop: for type in supportedUTTypes {
            switch type {
            case .text:
                if let string = pasteboard.string {
                    externalContentItems[type] = .text(string)
                }
            case .image:
                if let image = pasteboard.image {
                    let fileName = pasteboard.itemProviders.first?.suggestedName
                    externalContentItems[type] = .image(image: image, fileName: fileName)
                    break loop
                }
            case .fild:
                if let data = pasteboard.data(forPasteboardType: type.identifier), let fileName = pasteboard.itemProviders.first?.suggestedName {
                    externalContentItems[type] = .fild(data, fileName: fileName)
                    break loop
                }
            default: break
            }
        }
        if !externalContentItems.isEmpty {
            analytics.track(JournalAnalyticsEvent.importFromPasteboardStarted)
            coordinator.showImportContentView(PrefilledExternalContent(externalContentItems))
        }
    }

    func importFiles(_ result: Result<[URL], Error>, isCustomFieldDefinition: Bool) {
        analytics.track(JournalAnalyticsEvent.importFromFilesStarted)
        run { () throws(JournalError) in
            if isCustomFieldDefinition {
                try importCustomFieldDefinition(result)
            } else {
                try importAnyFiles(result: result)
            }
        }
    }

    private func importAnyFiles(result: Result<[URL], Error>) throws(JournalError) {
        let urls = try JournalError.wrap(result.get())
        let externalContentItems: [UTType: [ExternalContentItem]] = [.fileURL: urls.map(ExternalContentItem.fileURL)]
        coordinator.showImportContentView(PrefilledExternalContent(externalContentItems))
    }

    private func importCustomFieldDefinition(_ result: Result<[URL], Error>) throws(JournalError) {
        let urls = try JournalError.wrap(result.get())
        let url = try urls.first.unwrap()
        let uti = try url.secure.resourceValues(forKeys: [.contentTypeKey]).contentType.unwrap()
        if uti.conforms(to: .fild) {
            coordinator.showImportContentView(PrefilledExternalContent([.fild: .fileURL(url)]))
        } else {
            throw JournalError.unexpected()
        }
    }

    func addAttachments(_ result: Result<[AttachmentContent], JournalError>) {
        run { () throws(JournalError) in
            let attachments = try result.get()
            coordinator.showImportContentView(AttachmentsExternalContent(attachments))
        }
    }

    @objc
    func checkPasteboardContent() {
        hasPasteboardContent = UIPasteboard.general.contains(pasteboardTypes: supportedUTTypes.map(\.identifier))
    }

    @objc
    func refreshCallerIDStatus() {
        Task {
            await updateCallerIDStatus()
        }
    }

    func updateCallerIDStatus() async {
        isCallerIDEnabled = await CXCallDirectoryManager.sharedInstance.journal.isExtensionEnabled()
    }
}
