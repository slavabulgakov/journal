import SwiftUI

extension UIHostingController {
    convenience init(rootView: Content, title: String?) {
        self.init(rootView: rootView)
        self.title = title
    }
}
