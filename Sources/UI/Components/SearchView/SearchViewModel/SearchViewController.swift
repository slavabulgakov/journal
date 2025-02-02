import UIKit

final class SearchViewController: UIViewController, SearchViewModelDelegate, UITableViewDataSource, UITableViewDelegate {
    private let viewModel: SearchViewModel2
    private lazy var tableView = UITableView()
    private var loadingView: UIView?

    init(_ viewModel: SearchViewModel2) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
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
    }

    func searchViewModelDidStartSearching() {
        let l: UIView
        if let loadingView {
            l = loadingView
        } else {
            l = makeLoadingView()
            view.addSubview(l)
            NSLayoutConstraint.activate([
                l.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                l.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            ])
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

        NSLayoutConstraint.activate([
            spinner.topAnchor.constraint(equalTo: loadingView.topAnchor),
            label.topAnchor.constraint(equalTo: spinner.bottomAnchor),
            label.bottomAnchor.constraint(equalTo: loadingView.bottomAnchor),

            spinner.centerXAnchor.constraint(equalTo: loadingView.centerXAnchor),
            label.centerXAnchor.constraint(equalTo: loadingView.centerXAnchor),
        ])

        return loadingView
    }

    func searchViewModelDidFinishSearching() {
        loadingView?.isHidden = true
        tableView.isHidden = false
        tableView.reloadData()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.notesCount
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let id = "searchCellId"
        let cell = tableView.dequeueReusableCell(withIdentifier: id) ?? UITableViewCell(style: .default, reuseIdentifier: id)
        var content = cell.defaultContentConfiguration()
        content.text = viewModel.title(at: indexPath.row)
        content.secondaryAttributedText = viewModel.subtitle(at: indexPath.row)
        cell.contentConfiguration = content

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        viewModel.showNote(at: indexPath.row)
        tableView.deselectRow(at: indexPath, animated: true) // fix it
    }
}
