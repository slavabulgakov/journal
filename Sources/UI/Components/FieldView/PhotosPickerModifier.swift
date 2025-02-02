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
    init(photoPickerIsShown: Binding<Bool>, completion: @MainActor @escaping (Result<AttachmentContent, Error>) -> Void) {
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
                    completion(
                        result.flatMap({ data in
                            if let data = data {
                                return .success(.data(data, fileName: resource.originalFilename))
                            } else {
                                return .failure(JournalError.unexpected())
                            }
                        })
                    )
                }
            }
        }
    }
}

@available(iOS 16.0, *)
extension View {
    func photosPicker(isPresented: Binding<Bool>, onCompletion: @MainActor @escaping (Result<AttachmentContent, Error>) -> Void) -> some View {
        modifier(PhotosPickerModifier(viewModel: PhotosPickerModifierViewModel(photoPickerIsShown: isPresented, completion: onCompletion)))
    }
}
