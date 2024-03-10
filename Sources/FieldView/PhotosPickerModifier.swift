import SwiftUI
import PhotosUI
import Combine

struct PhotoData {
    let fileName: String
    let data: Data
}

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
    init(photoPickerIsShown: Binding<Bool>, completion: @escaping (Result<PhotoData, Error>) -> Void) {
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
                                return .success(PhotoData(fileName: resource.originalFilename, data: data))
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
    @MainActor 
    func photosPicker(isPresented: Binding<Bool>, onCompletion: @escaping (Result<PhotoData, Error>) -> Void) -> some View {
        modifier(PhotosPickerModifier(viewModel: PhotosPickerModifierViewModel(photoPickerIsShown: isPresented, completion: onCompletion)))
    }
}
