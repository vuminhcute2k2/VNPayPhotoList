//
//  ViewController.swift
//  VNPayListPhoto
//
//  Created by Minh Vũ on 9/9/25.
//

import UIKit

class PhotoListViewController: UIViewController {
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var searchBar: UISearchBar!
    
    private let viewModel: PhotoListViewModel
    private let reuseIdentifier = "PhotoTableViewCell"
    private var activityIndicator: UIActivityIndicatorView?
    
    init() {
        let repository = PhotoRepositoryImpl()
        let photoUseCase = PhotoUseCase(repository: repository)
        self.viewModel = PhotoListViewModel(photoUseCase: photoUseCase)
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        let repository = PhotoRepositoryImpl()
        let photoUseCase = PhotoUseCase(repository: repository)
        self.viewModel = PhotoListViewModel(photoUseCase: photoUseCase)
        super.init(coder: coder)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        viewModel.loadPhotos()
    }
    
    private func setupUI() {
        title = "List Photos"
        tableView.register(UINib(nibName: "PhotoTableViewCell", bundle: nil), forCellReuseIdentifier: reuseIdentifier)
        tableView.dataSource = self
        tableView.delegate = self
        
        let refreshControl = UIRefreshControl()
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        tableView.refreshControl = refreshControl
        
        searchBar.delegate = self
        searchBar.placeholder = "Search ID or Author name"
        
        activityIndicator = UIActivityIndicatorView(style: .medium)
        activityIndicator?.hidesWhenStopped = true
        view.addSubview(activityIndicator!)
        activityIndicator?.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            activityIndicator!.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator!.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupBindings() {
        viewModel.onPhotosUpdated = { [weak self] in
            self?.tableView.reloadData()
            self?.tableView.refreshControl?.endRefreshing()
        }
        
        viewModel.onLoadingChanged = { [weak self] isLoading in
            if isLoading {
                self?.activityIndicator?.startAnimating()
                if self?.tableView.refreshControl?.isRefreshing == false {
                    self?.showLoadingIndicator()
                }
            } else {
                self?.activityIndicator?.stopAnimating()
                self?.hideLoadingIndicator()
            }
        }
        
        viewModel.onError = { [weak self] error in
            let alert = UIAlertController(title: "Error", message: error.localizedDescription, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Retry", style: .default) { _ in
                self?.viewModel.loadPhotos(searchQuery: self?.searchBar.text, isRefresh: true)
            })
            alert.addAction(UIAlertAction(title: "OK", style: .cancel))
            self?.present(alert, animated: true)
        }
    }
    
    @objc private func refreshData() {
        let query = searchBar.text?.isEmpty == false ? searchBar.text! : nil
        viewModel.loadPhotos(searchQuery: query, isRefresh: true)
    }
    
    private func showLoadingIndicator() {
        let footerView = UIView(frame: CGRect(x: 0, y: 0, width: tableView.bounds.width, height: 50))
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.center = footerView.center
        indicator.startAnimating()
        footerView.addSubview(indicator)
        tableView.tableFooterView = footerView
    }
    
    private func hideLoadingIndicator() {
        tableView.tableFooterView = nil
    }
}

extension PhotoListViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.numberOfPhotos
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: reuseIdentifier, for: indexPath) as! PhotoTableViewCell
        let photo = viewModel.photo(at: indexPath)
        cell.configure(with: photo, viewModel: viewModel)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 300
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let indexPath = IndexPath(row: viewModel.numberOfPhotos - 1, section: 0)
        if viewModel.shouldLoadMore(for: indexPath) {
            let query = searchBar.text?.isEmpty == false ? searchBar.text! : nil
            viewModel.loadPhotos(searchQuery: query)
        }
    }
}

extension PhotoListViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        let useCase = PhotoUseCase(repository: PhotoRepositoryImpl())
        let validated = useCase.validateSearchQuery(searchText)
        if searchText != validated {
            searchBar.text = validated
        }
        NSObject.cancelPreviousPerformRequests(withTarget: self, selector: #selector(performSearch), object: nil)
        self.perform(#selector(performSearch), with: nil, afterDelay: 0.5)
    }
    
    @objc private func performSearch() {
        let query = searchBar.text?.isEmpty == false ? searchBar.text! : nil
        viewModel.loadPhotos(searchQuery: query, isRefresh: true)
    }
}
