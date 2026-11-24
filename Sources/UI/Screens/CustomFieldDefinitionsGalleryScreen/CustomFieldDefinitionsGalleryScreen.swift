import SwiftUI

struct CustomFieldDefinitionsGalleryScreen: View {
    @State private var error: JournalError?
    @State private var loadingField: (field: Fields.Field, task: Task<Void, Never>)?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    private var languageCode: String { locale.language.languageCode?.identifier ?? "en" }
    private var fetch: (URL) async throws -> Data = URLSession.data
    var coordinator: CustomFieldDefinitionsGalleryCoordinator
    var analytics: AnalyticsManagerProtocol

    var body: some View {
        NavigationStack {
            LoadableContent(
                isEmpty: \.isEmpty,
                load: loadFields
            ) { fields in
                List(fields, id: \.id) { field in
                    makeButton(for: field)
                }
                .foregroundStyle(Color(.label))
            }
            .toolbar(content: {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            })
            .navigationTitle("Fields Gallery")
        }
        .alert(error: $error) {}
        .onAppear { analytics.track(CustomFieldDefinitionTracking.Screen.gallery) }
        .onDisappear {
            loadingField?.task.cancel()
            loadingField = nil
        }
    }

    private func makeButton(for field: Fields.Field) -> some View {
        Button(action: {
            if loadingField == nil {
                loadField(field)
            } else {
                loadingField?.task.cancel()
                loadingField = nil
            }
        }, label: {
            HStack {
                Text(field.title)
                Spacer()
                if let loadingField, loadingField.field.id == field.id {
                    ProgressView().progressViewStyle(CircularProgressViewStyle())
                }
            }
        })
        .disabled(loadingField != nil && loadingField?.field.id != field.id)
    }

    private func loadFields() async throws -> [Fields.Field] {
        let url = Constants.cloudflareR2.appendingPathComponent("fields/v1/\(languageCode)/menu.json")
        let data = try await fetch(url)
        let fields = try JSONDecoder().journal.decode(Fields.self, from: data)
        return fields.fields
    }

    private func loadField(_ field: Fields.Field) {
        let task = Task {
            do {
                let url = Constants.cloudflareR2.appendingPathComponent(field.path)
                let data = try await fetch(url)
                coordinator.showImportContentView(PrefilledExternalContent([.fild: .fild(data, fileName: field.title)]))
            } catch let error as JournalError {
                self.error = error
            } catch is CancellationError {
            } catch let error as URLError where error.code == .cancelled {
            } catch {
                self.error = JournalError.unexpected(originalError: error)
            }
            if loadingField?.field.id == field.id {
                loadingField = nil
            }
        }
        loadingField = (field, task)
    }
}

private struct Fields: Decodable {
    let fields: [Field]

    struct Field: Identifiable, Decodable {
        let id: String
        let title: String
        let path: String
    }
}
