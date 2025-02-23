import UIKit

final class SearchViewController<Factory: SearchNotesFetchRequestFactory>: UIViewController, SearchViewModelDelegate, UITableViewDataSource, UITableViewDelegate {
    private let viewModel: SearchViewModel<Factory>
    private lazy var tableView = UITableView()
    private var loadingView: UIView?
    private var loadingViewBottomConstraint: NSLayoutConstraint?
    private var keyboardHeight: CGFloat = 0 {
        didSet {
            loadingViewBottomConstraint?.constant = -keyboardHeight
        }
    }

    init(_ viewModel: SearchViewModel<Factory>) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        viewModel.delegate = self
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: UIResponder.keyboardWillHideNotification, object: nil)
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
    }

    @objc
    private func adjustForKeyboard(notification: Notification) {
        guard let keyboardValue = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }

        let keyboardScreenEndFrame = keyboardValue.cgRectValue
        keyboardHeight = view.convert(keyboardScreenEndFrame, from: view.window).height

        if notification.name == UIResponder.keyboardWillHideNotification {
            tableView.contentInset = .zero
        } else {
            tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardHeight - view.safeAreaInsets.bottom, right: 0)
        }

        tableView.scrollIndicatorInsets = tableView.contentInset
    }

    func searchViewModelDidStartSearching() {
        let l: UIView
        if let loadingView {
            l = loadingView
        } else {
            l = makeLoadingView()
            view.addSubview(l)
            let constraint = l.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -keyboardHeight)
            NSLayoutConstraint.activate([
                l.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                l.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                l.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
                constraint
            ])
            loadingViewBottomConstraint = constraint
            loadingView = l
        }
        l.isHidden = false
        tableView.isHidden = true
    }

    private func makeLoadingView() -> UIView {
        let loadingView = UIView()
        loadingView.translatesAutoresizingMaskIntoConstraints = false

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = "Searching..."
        label.textColor = .gray
        loadingView.addSubview(label)

        let spinner = UIActivityIndicatorView(style: .large)
        spinner.startAnimating()
        spinner.translatesAutoresizingMaskIntoConstraints = false
        loadingView.addSubview(spinner)

        let backView = UIView()
        backView.translatesAutoresizingMaskIntoConstraints = false
        backView.addSubview(loadingView)

        NSLayoutConstraint.activate([
            spinner.topAnchor.constraint(equalTo: loadingView.topAnchor),
            label.topAnchor.constraint(equalTo: spinner.bottomAnchor),
            label.bottomAnchor.constraint(equalTo: loadingView.bottomAnchor),

            spinner.centerXAnchor.constraint(equalTo: loadingView.centerXAnchor),
            label.centerXAnchor.constraint(equalTo: loadingView.centerXAnchor),

            loadingView.centerXAnchor.constraint(equalTo: backView.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: backView.centerYAnchor),
        ])

        return backView
    }

    func searchViewModelDidFinishSearching() {
        loadingView?.isHidden = true
        tableView.isHidden = false
        tableView.reloadData()
    }

    func searchViewModelDidFinishSearching(with error: Error) {
        loadingView?.isHidden = true
        let alert = UIAlertController(title: "Error", message: error.localizedDescription, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Close", style: .default))
        present(alert, animated: true)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.notesCount
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: UITableViewCell
        let cellIdentifier = "searchCellId"
        if let c = tableView.dequeueReusableCell(withIdentifier: cellIdentifier) {
            cell = c
        } else {
            cell = UITableViewCell(style: .default, reuseIdentifier: cellIdentifier)
        }
        var content = cell.defaultContentConfiguration()
        content.text = viewModel.title(at: indexPath.row)
        content.secondaryAttributedText = viewModel.subtitle(at: indexPath.row)
        cell.contentConfiguration = content

        return cell
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        viewModel.headerText
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        viewModel.showNote(at: indexPath.row)
    }
}
