import SwiftUI

struct ActionLinksGalleryScreen: View {
    @State private var error: Error?
    @State private var actionLinks = [URL]()
    @Environment(\.dismiss) private var dismiss
    var coordinator: ActionLinksGalleryCoordinator

    var body: some View {
        NavigationStack {
            List(actionLinks, id: \.self) { url in
                Button(url.deletingPathExtension().lastPathComponent, action: {
                    coordinator.showImportContentView(PrefilledExternalContent([.fild: .fileURL(url)]))
                })
            }
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: { dismiss() })
                }
            })
            .navigationTitle("Action Links Gallery")
        }
        .errorAlert(error: $error)
        .onAppear(perform: loadActionLinks)
    }

    private func loadActionLinks() {
        do throws(JournalError) {
            let source = try Bundle.main.url(forResource: "ActionLinksGallery", withExtension: nil).unwrap()
            let enumerator = try FileManager.default.enumerator(at: source, includingPropertiesForKeys: nil).unwrap()
            var urls = [URL]()
            for case let url as URL in enumerator where url.pathExtension == "fild" {
                urls.append(url)
            }
            actionLinks = urls
        } catch {
            self.error = error
        }
    }
}
