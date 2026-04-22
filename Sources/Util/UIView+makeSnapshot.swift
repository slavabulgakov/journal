import UIKit

extension UIView {
    func makeSnapshot() -> UIImage {
        // This value was chosen because larger values exceed the memory limit.
        let height: CGFloat = 300

        let size = CGSize(width: (height / bounds.height) * bounds.width, height: height)
        return UIGraphicsImageRenderer(size: size).image { _ in
            drawHierarchy(in: CGRect(origin: .zero, size: size), afterScreenUpdates: true)
        }
    }
}
