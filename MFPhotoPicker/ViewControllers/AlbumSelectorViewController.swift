//
//  AlbumSelectorViewController.swift
//  CustomPhotoPicker
//
//  Created by Meiwenjie on 2025/10/18.
//

import UIKit

/// 相册选择器视图控制器
class AlbumSelectorViewController: UIViewController {
    
    // MARK: - Properties
    
    var albums: [PhotoAlbum] = []
    var selectedAlbum: PhotoAlbum?
    var onAlbumSelected: ((PhotoAlbum) -> Void)?
    
    // MARK: - UI Components
    
    private lazy var tableView: UITableView = {
        let table = UITableView(frame: .zero, style: .plain)
        table.delegate = self
        table.dataSource = self
        table.register(AlbumCell.self, forCellReuseIdentifier: AlbumCell.reuseIdentifier)
        table.rowHeight = 76
        table.separatorInset = UIEdgeInsets(top: 0, left: 88, bottom: 0, right: 0)
        return table
    }()
    
    private let headerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        return view
    }()
    
    private let handleBar: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray3
        view.layer.cornerRadius = 2.5
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "选择相册"
        label.font = .systemFont(ofSize: 17, weight: .semibold)
        label.textAlignment = .center
        return label
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadAlbumThumbnails()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(headerView)
        headerView.addSubview(handleBar)
        headerView.addSubview(titleLabel)
        view.addSubview(tableView)
        
        headerView.translatesAutoresizingMaskIntoConstraints = false
        handleBar.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            headerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerView.heightAnchor.constraint(equalToConstant: 60),
            
            handleBar.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 8),
            handleBar.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            handleBar.widthAnchor.constraint(equalToConstant: 40),
            handleBar.heightAnchor.constraint(equalToConstant: 5),
            
            titleLabel.centerXAnchor.constraint(equalTo: headerView.centerXAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -12),
            
            tableView.topAnchor.constraint(equalTo: headerView.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // MARK: - Private Methods
    
    private func loadAlbumThumbnails() {
        let service = PhotoPickerService.shared
        
        for (index, album) in albums.enumerated() {
            service.fetchPhotos(from: album) { [weak self] assets in
                guard let self = self, let firstAsset = assets.first else { return }
                
                let targetSize = CGSize(width: 120, height: 120)
                service.loadThumbnail(for: firstAsset, targetSize: targetSize) { image in
                    self.albums[index].thumbnail = image
                    
                    let indexPath = IndexPath(row: index, section: 0)
                    if self.tableView.indexPathsForVisibleRows?.contains(indexPath) == true {
                        self.tableView.reloadRows(at: [indexPath], with: .none)
                    }
                }
            }
        }
    }
}

// MARK: - UITableViewDataSource

extension AlbumSelectorViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return albums.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: AlbumCell.reuseIdentifier,
            for: indexPath
        ) as? AlbumCell else {
            return UITableViewCell()
        }
        
        let album = albums[indexPath.row]
        let isSelected = album == selectedAlbum
        cell.configure(with: album, isSelected: isSelected)
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension AlbumSelectorViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let album = albums[indexPath.row]
        selectedAlbum = album
        onAlbumSelected?(album)
        
        tableView.reloadData()
        
        dismiss(animated: true, completion: nil)
    }
}
