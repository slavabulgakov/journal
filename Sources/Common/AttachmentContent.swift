import UIKit

enum AttachmentContent {
    case image(image: UIImage, fileName: String?)
    case fileURL(URL)
    case data(Data, fileName: String)
}
