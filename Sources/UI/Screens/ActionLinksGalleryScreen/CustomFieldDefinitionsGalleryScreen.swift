import SwiftUI

struct CustomFieldDefinitionsGalleryScreen: View {
    @State private var error: Error?
    @State private var links = [URL]()
    @Environment(\.dismiss) private var dismiss
    var coordinator: CustomFieldDefinitionsGalleryCoordinator

    var body: some View {
        NavigationStack {
            List(links, id: \.self) { url in
                Button(url.deletingPathExtension().lastPathComponent, action: {
                    coordinator.showImportContentView(PrefilledExternalContent([.fild: .fileURL(url)]))
                })
            }
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: { dismiss() })
                }
            })
            .navigationTitle("Fields Gallery")
        }
        .errorAlert(error: $error)
        .onAppear(perform: loadCustomFieldDefinitions)
    }

    private func loadCustomFieldDefinitions() {
        do throws(JournalError) {
            let source = try Bundle.main.url(forResource: "CustomFieldDefinitionsGallery", withExtension: nil).unwrap()
            let enumerator = try FileManager.default.enumerator(at: source, includingPropertiesForKeys: nil).unwrap()
            var urls = [URL]()
            for case let url as URL in enumerator where url.pathExtension == "fild" {
                urls.append(url)
            }
            links = urls
        } catch {
            self.error = error
        }
    }
}
