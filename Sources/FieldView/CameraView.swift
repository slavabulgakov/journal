import SwiftUI

struct ImagePicker: UIViewControllerRepresentable {
    private let completion: (Result<PhotoData, Error>) -> Void
    
    init(completion: @escaping (Result<PhotoData, Error>) -> Void) {
        self.completion = completion
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    func makeUIViewController(context: UIViewControllerRepresentableContext<ImagePicker>) -> UIImagePickerController {
        let imagePicker = UIImagePickerController()
        imagePicker.allowsEditing = false
        imagePicker.sourceType = .camera
        imagePicker.mediaTypes = UIImagePickerController.availableMediaTypes(for: .camera) ?? []
        imagePicker.delegate = context.coordinator
        context.coordinator.completion = completion
        return imagePicker
    }
 
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: UIViewControllerRepresentableContext<ImagePicker>) {}
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        var completion: ((Result<PhotoData, Error>) -> Void) = { _ in
            log(log: "Completion closure should be assigned", type: .error)
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            do {
                let result: Result<PhotoData, Error>
                if let image = info[.originalImage] as? UIImage {
                    let data = try annotateError(image.jpegData(compressionQuality: 0.9).unwrap())
                    let fileName = UUID().uuidString + ".jpg"
                    result = .success(PhotoData(fileName: fileName, data: data))
                } else if let url = info[.mediaURL] as? URL {
                    let data = try annotateError(Data(contentsOf: url))
                    let fileName = url.lastPathComponent
                    result = .success(PhotoData(fileName: fileName, data: data))
                } else {
                    throw SourceLocationError(error: JournalError.unexpected())
                }
                completion(result)
            } catch {
                completion(.failure(error))
            }
            picker.dismiss(animated: true)
        }
    }
}
