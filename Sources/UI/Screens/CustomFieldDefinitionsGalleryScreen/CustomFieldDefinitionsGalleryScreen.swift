import SwiftUI

struct CustomFieldDefinitionsGalleryScreen: View {
    @State private var error: Error?
    @State private var fileLinks = [URL]()
    @Environment(\.dismiss) private var dismiss
    var coordinator: CustomFieldDefinitionsGalleryCoordinator
    var analytics: AnalyticsManagerProtocol

    var body: some View {
        NavigationStack {
            List(fileLinks, id: \.self) { link in
                Button(link.deletingPathExtension().lastPathComponent, action: {
                    coordinator.showImportContentView(PrefilledExternalContent([.fild: .fileURL(link)]))
                })
            }
            .foregroundStyle(Color(.label))
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: { dismiss() })
                }
            })
            .navigationTitle("Fields Gallery")
        }
        .errorAlert(error: $error)
        .onAppear(perform: loadCustomFieldDefinitions)
        .onAppear { analytics.track(JournalAnalyticsEvent.screenOpened(.customFieldDefinitionsGallery)) }
    }

    private func loadCustomFieldDefinitions() {
        do throws(JournalError) {
            let source = try Bundle.main.url(forResource: "CustomFieldDefinitionsGallery", withExtension: nil).unwrap()
            let enumerator = try FileManager.default.enumerator(at: source, includingPropertiesForKeys: nil).unwrap()
            var fileLinks = [URL]()
            for case let link as URL in enumerator where link.pathExtension == "fild" {
                fileLinks.append(link)
            }
            self.fileLinks = fileLinks
        } catch {
            self.error = error
        }
    }
}
