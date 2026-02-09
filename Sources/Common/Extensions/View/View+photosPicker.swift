import SwiftUI
@preconcurrency import PhotosUI
import Combine

private struct PhotosPickerModifier: ViewModifier {
    @ObservedObject var viewModel: PhotosPickerModifierViewModel
    
    func body(content: Content) -> some View {
        content
            .photosPicker(isPresented: viewModel.photoPickerIsShown, selection: $viewModel.item, photoLibrary: .shared())
    }
}

private final class PhotosPickerModifierViewModel: ObservableObject {
    var photoPickerIsShown: Binding<Bool>
    @Published var item: PhotosPickerItem?
    var cancellable: AnyCancellable?
    
    @MainActor
    init(photoPickerIsShown: Binding<Bool>, completion: @MainActor @escaping (Result<AttachmentContent, JournalError>) -> Void) {
        self.photoPickerIsShown = photoPickerIsShown
        cancellable = $item.sink { item in
            guard
                let item = item,
                let id = item.itemIdentifier,
                let asset = PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject,
                let resource = PHAssetResource.assetResources(for: asset).first
            else { return }
            item.loadTransferable(type: Data.self) { result in
                DispatchQueue.main.async {
                    let r: Result<AttachmentContent, JournalError>
                    switch result {
                    case .success(let data?):
                        r = .success(.data(data, fileName: resource.originalFilename))
                    case .success:
                        r = .failure(JournalError.unexpected())
                    case .failure(let error):
                        r = .failure(JournalError.unexpected(originalError: error))
                    }
                    completion(r)
                }
            }
        }
    }
}

private struct MultiplePhotosPickerModifier: ViewModifier {
    @State var items = [PhotosPickerItem]()
    @Binding var photoPickerIsShown: Bool
    var completion: (Result<[AttachmentContent], JournalError>) -> Void

    func body(content: Content) -> some View {
        content
            .photosPicker(isPresented: $photoPickerIsShown, selection: $items, photoLibrary: .shared())
            .onChange(of: items) { newValue in
                guard newValue.count > 0 else { return }
                Task {
                    await handleSelectionChange(items: newValue)
                    items.removeAll()
                }
            }
    }

    private func handleSelectionChange(items: [PhotosPickerItem]) async {
        async let attachments: [AttachmentContent] = withThrowingTaskGroup(of: (Data, String).self) { group in
            for item in items {
                group.addTask {
                    let id = try item.itemIdentifier.unwrap()
                    let asset = try PHAsset.fetchAssets(withLocalIdentifiers: [id], options: nil).firstObject.unwrap()
                    let resource = try PHAssetResource.assetResources(for: asset).first.unwrap()
                    let data = try await item.loadTransferable(type: Data.self).unwrap()
                    return (data, resource.originalFilename)
                }
            }
            var results: [(Data, String)] = []
            for try await data in group {
                results.append(data)
            }
            return results.map({ data, fileName in .data(data, fileName: fileName) })
        }
        do {
            completion(.success(try await attachments))
        } catch let error as JournalError {
            completion(.failure(error))
        } catch {
            completion(.failure(.unexpected(originalError: error)))
        }
    }
}

extension View {
    func photosPicker(isPresented: Binding<Bool>, onCompletion: @MainActor @escaping (Result<AttachmentContent, JournalError>) -> Void) -> some View {
        modifier(PhotosPickerModifier(viewModel: PhotosPickerModifierViewModel(photoPickerIsShown: isPresented, completion: onCompletion)))
    }

    func photosPicker(isPresented: Binding<Bool>, onCompletion: @escaping (Result<[AttachmentContent], JournalError>) -> Void) -> some View {
        modifier(MultiplePhotosPickerModifier(photoPickerIsShown: isPresented, completion: onCompletion))
    }
}
