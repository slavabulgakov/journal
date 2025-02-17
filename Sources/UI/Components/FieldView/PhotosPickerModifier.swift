import SwiftUI
@preconcurrency import PhotosUI
import Combine

@available(iOS 16.0, *)
struct PhotosPickerModifier: ViewModifier {
    @ObservedObject var viewModel: PhotosPickerModifierViewModel
    
    func body(content: Content) -> some View {
        content
            .photosPicker(isPresented: viewModel.photoPickerIsShown, selection: $viewModel.item, photoLibrary: .shared())
    }
}

@available(iOS 16.0, *)
final class PhotosPickerModifierViewModel: ObservableObject {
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

@available(iOS 16.0, *)
extension View {
    func photosPicker(isPresented: Binding<Bool>, onCompletion: @MainActor @escaping (Result<AttachmentContent, JournalError>) -> Void) -> some View {
        modifier(PhotosPickerModifier(viewModel: PhotosPickerModifierViewModel(photoPickerIsShown: isPresented, completion: onCompletion)))
    }
}
