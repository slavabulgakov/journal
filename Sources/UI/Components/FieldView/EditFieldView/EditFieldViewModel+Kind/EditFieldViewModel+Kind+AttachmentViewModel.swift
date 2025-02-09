import Foundation
import CoreData
import Photos

extension EditFieldViewModel.Kind {
    final class AttachmentViewModel: BaseViewModel {
        @Published var value: Attachment?
        private let context: NSManagedObjectContext

        init(context: NSManagedObjectContext, attachment: Attachment?) {
            self.value = attachment
            self.context = context
        }

        func addAttachment(_ result: Result<[URL], Error>) {
            let result = result.flatMap { urls in
                urls.first.map(AttachmentContent.fileURL).map(Result.success) ?? .failure(JournalError.unexpected())
            }
            addAttachment(result)
        }

        func addAttachment(_ result: Result<AttachmentContent, Error>) {
            run {
                let attachment = try JournalError.logAsUnexpectedError(result.get())
                let data: Data
                let fileName: String
                switch attachment {
                case .image(let image, let name):
                    data = try image.jpegData(compressionQuality: 0.9).unwrap()
                    fileName = name ?? UUID().uuidString + ".jpg"
                case .fileURL(let url):
                    fileName = url.lastPathComponent
                    data = try JournalError.logAsUnexpectedError(Data(contentsOf: url))
                case .data(let d, let f):
                    data = d
                    fileName = f
                }
                if let attachment = value {
                    context.delete(attachment)
                }
                value = Attachment.insert(context: context, data: data, fileName: fileName)
            }
        }

        func requestGalleryAuthorizationIfNeeded(onSuccess: @escaping () -> Void, onDenied: @escaping () -> Void) {
            switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
            case .authorized, .limited:
                onSuccess()
            case .notDetermined:
                PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
                    switch status {
                    case .authorized, .limited:
                        onSuccess()
                    case .notDetermined, .restricted, .denied:
                        break
                    @unknown default:
                        break
                    }
                }
            case .denied, .restricted:
                onDenied()
            @unknown default:
                break
            }
        }
    }
}
