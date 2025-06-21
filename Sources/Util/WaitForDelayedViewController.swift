import UIKit

final class WaitForDelayedViewController: UIViewController {
    private let task: () async throws(JournalError) -> UIViewController
    private let cancel: () -> Void

    init(cancel: @MainActor @escaping () -> Void, task: @escaping () async throws(JournalError) -> UIViewController) {
        self.cancel = cancel
        self.task = task
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        let spinner = UIActivityIndicatorView(style: .large)
        view.addSubview(spinner)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
        spinner.startAnimating()
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(cancelButtonTap))
    }

    @objc
    private func cancelButtonTap() {
        cancel()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Task {
            do throws(JournalError) {
                let vc = try await task()
                navigationController?.setViewControllers([vc], animated: false)
            } catch {
                let alert = UIAlertController(title: "Error", message: error.localizedDescription, preferredStyle: .alert)
                alert.addAction(.init(title: "Close", style: .default, handler: { _ in
                    self.cancel()
                }))
                present(alert, animated: true)
                log(error)
            }
        }
    }
}
