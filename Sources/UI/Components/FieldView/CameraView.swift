import SwiftUI

struct ImagePicker: UIViewControllerRepresentable {
    private let completion: (Result<FilesData, Error>) -> Void
    
    init(completion: @escaping (Result<FilesData, Error>) -> Void) {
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
        var completion: ((Result<FilesData, Error>) -> Void) = { _ in
            log(log: "Completion closure should be assigned", type: .error)
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            do {
                let result: Result<FilesData, Error>
                if let image = info[.originalImage] as? UIImage {
                    result = .success(.images([image]))
                } else if let url = info[.mediaURL] as? URL {
                    result = .success(.urls([url]))
                } else {
                    throw JournalError.unexpected()
                }
                completion(result)
            } catch {
                completion(.failure(error))
            }
            picker.dismiss(animated: true)
        }
    }
}
