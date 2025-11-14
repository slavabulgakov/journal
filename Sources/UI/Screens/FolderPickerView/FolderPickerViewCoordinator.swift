import UIKit

final class FolderPickerViewCoordinator: BaseModalCoordinator2<PickedFolder> {
    let serviceLocator: ServiceLocator

    init(navigationController: UINavigationController, serviceLocator: ServiceLocator, onFinish: @escaping (PickedFolder?) -> Void) {
        self.serviceLocator = serviceLocator
        super.init(navigationController, onFinish: onFinish)
    }
    
    func start() {
        let view = serviceLocator.make(factory: FolderPickerView.init, parameters: self)
        super.start(view: view)
    }

    func askFolderName() async -> String? {
        let alert = UIAlertController(title: "New Folder", message: "Enter a name for this folder", preferredStyle: .alert)
        alert.addTextField()
        let delegate = Delegate()
        alert.textFields?.first?.delegate = delegate
        return await withCheckedContinuation { continuation in
            let save = UIAlertAction(title: "Save", style: .default) { _ in
                guard let text = alert.textFields?.first?.text, !text.isEmpty else {
                    log(.unexpected())
                    return
                }
                continuation.resume(returning: text)
            }
            save.isEnabled = false
            alert.addAction(save)

            delegate.onChange = { text in
                save.isEnabled = !text.isEmpty
            }

            let cancel = UIAlertAction(title: "Cancel", style: .cancel) { _ in
                continuation.resume(returning: nil)
            }
            alert.addAction(cancel)
            viewController.present(alert, animated: true)
        }
    }

    private final class Delegate: NSObject, UITextFieldDelegate {
        var onChange: ((String) -> Void)?

        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            guard let text = textField.text else { return true }
            let newText = (text as NSString).replacingCharacters(in: range, with: string)
            onChange?(newText)
            return true
        }
    }
}
