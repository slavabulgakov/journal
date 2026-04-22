import UIKit

extension UIView {
    func makeSnapshot() -> UIImage {
        let height: CGFloat = 1000
        let size = CGSize(width: (height / bounds.height) * bounds.width, height: height)
        return UIGraphicsImageRenderer(size: size).image { _ in
            drawHierarchy(in: CGRect(origin: .zero, size: size), afterScreenUpdates: true)
        }
    }
}
