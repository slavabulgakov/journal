import UIKit

extension UIViewController {
    func presentError(_ error: JournalError, onClose: (() -> Void)? = nil) {
        let alert = UIAlertController(title: "Error", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(.init(title: "Close", style: .default, handler: { _ in
            onClose?()
        }))
        present(alert, animated: true)
        log(error)
    }
}
