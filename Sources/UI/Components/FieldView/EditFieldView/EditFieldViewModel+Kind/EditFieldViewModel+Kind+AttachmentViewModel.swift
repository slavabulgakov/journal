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
            run { () throws(JournalError) in
                let url = try JournalError.wrap(result.get()).first.unwrap()
                addAttachment(.fileURL(url))
            }
        }

        func addAttachment(_ result: Result<AttachmentContent, JournalError>) {
            run { () throws(JournalError) in
                addAttachment(try result.get())
            }
        }

        func addAttachment(_ attachment: AttachmentContent) {
            run { () throws(JournalError) in
                let data: Data
                let fileName: String
                switch attachment {
                case .image(let image, let name):
                    data = try image.jpegData(compressionQuality: 0.9).unwrap()
                    fileName = name ?? UUID().uuidString + ".jpg"
                case .fileURL(let url):
                    fileName = url.lastPathComponent
                    data = try JournalError.wrap(Data(contentsOf: url))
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
