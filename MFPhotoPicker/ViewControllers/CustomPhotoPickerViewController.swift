//
//  CustomPhotoPickerViewController.swift
//  CustomPhotoPicker
//
//  Created by Meiwenjie on 2025/10/18.
//

import UIKit
import Photos

/// 自定义相册选择器主控制器
class CustomPhotoPickerViewController: UIViewController {
    
    // MARK: - Properties
    
    private let configuration: PhotoPickerConfiguration
    private let service = PhotoPickerService.shared
    
    private var albums: [PhotoAlbum] = []
    private var currentAlbum: PhotoAlbum?
    private var photos: [PHAsset] = []
    private var selectedAssets: Set<PHAsset> = []
    private var selectedSampleImages: Set<Int> = []  // 存储选中的示例图片索引
    
    private var topActionHeightConstraint: NSLayoutConstraint?
    
    // MARK: - Callbacks
    
    var onPhotosSelected: (([PHAsset]) -> Void)?
    var onSampleImageSelected: ((SampleImageItem) -> Void)?  // 单个示例图片选择回调
    var onSampleImagesCompleted: (([SampleImageItem]) -> Void)?  // 完成时返回选中的示例图片
    var onCameraSelected: (() -> Void)?
    var onCancel: (() -> Void)?
    
    // MARK: - UI Components (Sliding Panel Type)
    
    private var topContainerView: UIView?
    private var animatedImageView: AnimatedImageView?
    private var slidingPanelView: SlidingPanelView?
    
    // MARK: - UI Components (Common)
    
    private lazy var albumSelectorButton: AlbumSelectorButton = {
        let button = AlbumSelectorButton()
        button.addTarget(self, action: #selector(albumSelectorButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private lazy var topActionCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumInteritemSpacing = configuration.gridSpacing
        layout.minimumLineSpacing = configuration.gridSpacing
        layout.sectionInset = .zero
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.isScrollEnabled = false  // 禁用滚动，让它自适应高度
        collectionView.allowsMultipleSelection = true  // 允许多选
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(CameraCell.self, forCellWithReuseIdentifier: CameraCell.reuseIdentifier)
        collectionView.register(SampleImageCell.self, forCellWithReuseIdentifier: SampleImageCell.reuseIdentifier)
        return collectionView
    }()
    
    private lazy var photoGridCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = configuration.gridSpacing
        layout.minimumLineSpacing = configuration.gridSpacing
        layout.sectionInset = .zero
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .systemBackground
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.allowsMultipleSelection = configuration.allowsMultipleSelection
        collectionView.register(PhotoGridCell.self, forCellWithReuseIdentifier: PhotoGridCell.reuseIdentifier)
        return collectionView
    }()
    
    private lazy var permissionGuideView: PermissionGuideView = {
        let view = PermissionGuideView()
        view.isHidden = true
        view.onSettingsButtonTapped = { [weak self] in
            self?.service.openSettings()
        }
        return view
    }()
    
    private lazy var doneButton: UIBarButtonItem = {
        let button = UIBarButtonItem(
            title: "完成",
            style: .done,
            target: self,
            action: #selector(doneButtonTapped)
        )
        return button
    }()
    
    private lazy var cancelButton: UIBarButtonItem = {
        let button = UIBarButtonItem(
            title: "取消",
            style: .plain,
            target: self,
            action: #selector(cancelButtonTapped)
        )
        return button
    }()
    
    // MARK: - Initialization
    
    init(configuration: PhotoPickerConfiguration = .default) {
        self.configuration = configuration
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        self.configuration = .default
        super.init(coder: coder)
    }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        
        switch configuration.type {
        case .slidingPanel:
            setupSlidingPanelUI()
        case .standard:
            setupStandardUI()
        }
        
        setupNavigationBar()
        checkPermissionAndLoadData()
        observePhotoLibraryChanges()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateTopActionHeight()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        animatedImageView?.startAnimating()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        animatedImageView?.stopAnimating()
    }
    
    // MARK: - Setup UI (Sliding Panel)
    
    private func setupSlidingPanelUI() {
        // 顶部容器（1/3高度）
        let topContainer = UIView()
        topContainer.backgroundColor = .black
        view.addSubview(topContainer)
        self.topContainerView = topContainer
        
        // 动图视图
        let animatedView = AnimatedImageView()
        topContainer.addSubview(animatedView)
        self.animatedImageView = animatedView
        
        // 滑动面板
        let slidingPanel = SlidingPanelView()
        slidingPanel.topHeightRatio = configuration.slidingPanelTopHeightRatio
        view.addSubview(slidingPanel)
        self.slidingPanelView = slidingPanel
        
        // 配置工具栏
        slidingPanel.configureToolbar(isMultipleSelection: configuration.allowsMultipleSelection)
        
        // 绑定按钮事件
        slidingPanel.cancelButton.addTarget(self, action: #selector(cancelButtonTapped), for: .touchUpInside)
        slidingPanel.doneButton.addTarget(self, action: #selector(doneButtonTapped), for: .touchUpInside)
        slidingPanel.albumSelectorButton.addTarget(self, action: #selector(albumSelectorButtonTapped), for: .touchUpInside)
        
        // 在滑动面板中添加内容
        setupSlidingPanelContent(in: slidingPanel.contentView)
        
        // 布局
        topContainer.translatesAutoresizingMaskIntoConstraints = false
        animatedView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            topContainer.topAnchor.constraint(equalTo: view.topAnchor),
            topContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topContainer.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: configuration.slidingPanelTopHeightRatio),
            
            animatedView.topAnchor.constraint(equalTo: topContainer.topAnchor),
            animatedView.leadingAnchor.constraint(equalTo: topContainer.leadingAnchor),
            animatedView.trailingAnchor.constraint(equalTo: topContainer.trailingAnchor),
            animatedView.bottomAnchor.constraint(equalTo: topContainer.bottomAnchor)
        ])
        
        // 加载动图
        loadAnimatedImage()
    }
    
    private func setupSlidingPanelContent(in containerView: UIView) {
        containerView.addSubview(topActionCollectionView)
        containerView.addSubview(photoGridCollectionView)
        containerView.addSubview(permissionGuideView)
        
        topActionCollectionView.translatesAutoresizingMaskIntoConstraints = false
        photoGridCollectionView.translatesAutoresizingMaskIntoConstraints = false
        permissionGuideView.translatesAutoresizingMaskIntoConstraints = false
        
        topActionHeightConstraint = topActionCollectionView.heightAnchor.constraint(equalToConstant: 0)
        
        NSLayoutConstraint.activate([
            topActionCollectionView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 8),
            topActionCollectionView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            topActionCollectionView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            topActionHeightConstraint!,
            
            photoGridCollectionView.topAnchor.constraint(equalTo: topActionCollectionView.bottomAnchor, constant: 8),
            photoGridCollectionView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            photoGridCollectionView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            photoGridCollectionView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            
            permissionGuideView.topAnchor.constraint(equalTo: topActionCollectionView.bottomAnchor),
            permissionGuideView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            permissionGuideView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            permissionGuideView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
    }
    
    // MARK: - Setup UI (Standard)
    
    private func setupStandardUI() {
        view.addSubview(topActionCollectionView)
        view.addSubview(photoGridCollectionView)
        view.addSubview(permissionGuideView)
        
        topActionCollectionView.translatesAutoresizingMaskIntoConstraints = false
        photoGridCollectionView.translatesAutoresizingMaskIntoConstraints = false
        permissionGuideView.translatesAutoresizingMaskIntoConstraints = false
        
        let topAnchor: NSLayoutYAxisAnchor
        if #available(iOS 11.0, *) {
            topAnchor = view.safeAreaLayoutGuide.topAnchor
        } else {
            topAnchor = topLayoutGuide.bottomAnchor
        }
        
        topActionHeightConstraint = topActionCollectionView.heightAnchor.constraint(equalToConstant: 0)
        
        NSLayoutConstraint.activate([
            topActionCollectionView.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            topActionCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topActionCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topActionHeightConstraint!,
            
            photoGridCollectionView.topAnchor.constraint(equalTo: topActionCollectionView.bottomAnchor, constant: 8),
            photoGridCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            photoGridCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            photoGridCollectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            permissionGuideView.topAnchor.constraint(equalTo: topActionCollectionView.bottomAnchor),
            permissionGuideView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            permissionGuideView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            permissionGuideView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // MARK: - Setup Navigation Bar
    
    private func setupNavigationBar() {
        if configuration.type == .standard {
            // 标准模式：显示导航栏
            navigationItem.leftBarButtonItem = cancelButton
            
            // 单选模式不显示完成按钮
            if configuration.allowsMultipleSelection {
                navigationItem.rightBarButtonItem = doneButton
            } else {
                navigationItem.rightBarButtonItem = nil
            }
            
            // 使用外部传入的标题或默认使用相册选择按钮
            if let customTitle = configuration.navigationTitle {
                title = customTitle
            } else {
                navigationItem.titleView = albumSelectorButton
            }
        } else {
            // 滑动面板模式：隐藏导航栏
            navigationController?.setNavigationBarHidden(true, animated: false)
        }
        
        updateDoneButtonState()
    }
    
    // MARK: - Data Loading
    
    private func checkPermissionAndLoadData() {
        let status = service.checkPermission()
        handlePermissionStatus(status)
    }
    
    private func handlePermissionStatus(_ status: PermissionStatus) {
        switch status {
        case .authorized, .limited:
            permissionGuideView.isHidden = true
            photoGridCollectionView.isHidden = false
            topActionCollectionView.isHidden = false
            loadAlbums()
            loadPhotos()
            
        case .denied:
            showPermissionGuide()
            
        case .notDetermined:
            requestPermission()
        }
    }
    
    private func requestPermission() {
        service.requestPermission { [weak self] status in
            self?.handlePermissionStatus(status)
        }
    }
    
    private func showPermissionGuide() {
        permissionGuideView.isHidden = false
        photoGridCollectionView.isHidden = true
        topActionCollectionView.isHidden = true
    }
    
    private func loadAlbums() {
        service.fetchAlbums { [weak self] albums in
            guard let self = self else { return }
            self.albums = albums
            
            if let firstAlbum = albums.first {
                self.currentAlbum = firstAlbum
                self.updateAlbumSelectorButton()
            }
        }
    }
    
    private func loadPhotos() {
        service.fetchPhotos(from: currentAlbum) { [weak self] assets in
            guard let self = self else { return }
            self.photos = assets
            self.photoGridCollectionView.reloadData()
        }
    }
    
    private func loadAnimatedImage() {
        guard let animatedView = animatedImageView else { return }
        
        if let url = configuration.animatedImageURL {
            animatedView.loadAnimatedImage(from: url, placeholder: configuration.animatedImagePlaceholder)
        } else if let data = configuration.animatedImageData {
            animatedView.loadAnimatedImage(data: data)
        } else if let placeholder = configuration.animatedImagePlaceholder {
            animatedView.loadAnimatedImage(from: nil, placeholder: placeholder)
        }
    }
    
    private func observePhotoLibraryChanges() {
        service.observePhotoLibraryChanges { [weak self] _ in
            self?.loadPhotos()
        }
    }
    
    // MARK: - Actions
    
    @objc private func albumSelectorButtonTapped() {
        let albumSelector = AlbumSelectorViewController()
        albumSelector.albums = albums
        albumSelector.selectedAlbum = currentAlbum
        albumSelector.onAlbumSelected = { [weak self] album in
            self?.currentAlbum = album
            self?.updateAlbumSelectorButton()
            self?.loadPhotos()
        }
        
        if #available(iOS 15.0, *) {
            if let sheet = albumSelector.sheetPresentationController {
                sheet.detents = [.medium(), .large()]
                sheet.prefersGrabberVisible = false
            }
        }
        
        present(albumSelector, animated: true)
        albumSelectorButton.isExpanded = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.albumSelectorButton.isExpanded = false
        }
    }
    
    @objc private func doneButtonTapped() {
        // 如果有选中的照片，返回照片
        if !selectedAssets.isEmpty {
            let selectedArray = Array(selectedAssets)
            onPhotosSelected?(selectedArray)
        }
        
        // 如果有选中的示例图片，返回示例图片
        if !selectedSampleImages.isEmpty {
            let selectedSampleImageItems = selectedSampleImages.sorted().compactMap { index -> SampleImageItem? in
                guard index < configuration.sampleImages.count else { return nil }
                return configuration.sampleImages[index]
            }
            onSampleImagesCompleted?(selectedSampleImageItems)
        }
        
        dismiss(animated: true, completion: nil)
    }
    
    @objc private func cancelButtonTapped() {
        onCancel?()
        dismiss(animated: true, completion: nil)
    }
    
    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            showAlert(title: "相机不可用", message: "当前设备不支持相机功能")
            return
        }
        
        onCameraSelected?()
    }
    
    // MARK: - Helper Methods
    
    private func updateAlbumSelectorButton() {
        guard let album = currentAlbum else { return }
        
        // 根据模式更新不同的按钮
        if configuration.type == .slidingPanel {
            slidingPanelView?.albumSelectorButton.configure(title: album.title)
        } else {
            albumSelectorButton.configure(title: album.title)
        }
    }
    
    private func updateDoneButtonState() {
        // 只要有选中的照片或示例图片，就启用完成按钮
        let hasSelection = !selectedAssets.isEmpty || !selectedSampleImages.isEmpty
        
        if configuration.type == .slidingPanel {
            slidingPanelView?.doneButton.isEnabled = hasSelection
        } else {
            doneButton.isEnabled = hasSelection
        }
    }
    
    private func updateTopActionHeight() {
        let cameraCount = configuration.allowsCamera ? 1 : 0
        let totalItems = cameraCount + configuration.sampleImages.count
        
        guard totalItems > 0 else {
            topActionHeightConstraint?.constant = 0
            return
        }
        
        // 计算需要的行数
        let rows = ceil(CGFloat(totalItems) / CGFloat(configuration.numberOfColumns))
        
        // 计算单个 cell 的宽度
        let spacing = configuration.gridSpacing * CGFloat(configuration.numberOfColumns - 1)
        let cellWidth = (topActionCollectionView.bounds.width - spacing) / CGFloat(configuration.numberOfColumns)
        
        // 计算总高度：行数 * cell高度 + 行间距
        let lineSpacing = configuration.gridSpacing * (rows - 1)
        let totalHeight = rows * cellWidth + lineSpacing
        
        topActionHeightConstraint?.constant = totalHeight
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UICollectionViewDataSource

extension CustomPhotoPickerViewController: UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == topActionCollectionView {
            let cameraCount = configuration.allowsCamera ? 1 : 0
            return cameraCount + configuration.sampleImages.count
        } else {
            return photos.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == topActionCollectionView {
            return configureTopActionCell(at: indexPath)
        } else {
            return configurePhotoGridCell(at: indexPath)
        }
    }
    
    private func configureTopActionCell(at indexPath: IndexPath) -> UICollectionViewCell {
        if configuration.allowsCamera && indexPath.item == 0 {
            return topActionCollectionView.dequeueReusableCell(
                withReuseIdentifier: CameraCell.reuseIdentifier,
                for: indexPath
            )
        } else {
            guard let cell = topActionCollectionView.dequeueReusableCell(
                withReuseIdentifier: SampleImageCell.reuseIdentifier,
                for: indexPath
            ) as? SampleImageCell else {
                return UICollectionViewCell()
            }
            
            let imageIndex = configuration.allowsCamera ? indexPath.item - 1 : indexPath.item
            if imageIndex < configuration.sampleImages.count {
                let item = configuration.sampleImages[imageIndex]
                cell.configure(with: item)
                
                // 恢复选中状态
                if selectedSampleImages.contains(imageIndex) {
                    topActionCollectionView.selectItem(at: indexPath, animated: false, scrollPosition: [])
                }
            }
            
            return cell
        }
    }
    
    private func configurePhotoGridCell(at indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = photoGridCollectionView.dequeueReusableCell(
            withReuseIdentifier: PhotoGridCell.reuseIdentifier,
            for: indexPath
        ) as? PhotoGridCell else {
            return UICollectionViewCell()
        }
        
        let asset = photos[indexPath.item]
        let scale = UIScreen.main.scale
        let cellSize = (photoGridCollectionView.bounds.width - configuration.gridSpacing * CGFloat(configuration.numberOfColumns - 1)) / CGFloat(configuration.numberOfColumns)
        let targetSize = CGSize(width: cellSize * scale, height: cellSize * scale)
        
        cell.configure(with: asset, targetSize: targetSize)
        cell.isSelected = selectedAssets.contains(asset)
        
        return cell
    }
}

// MARK: - UICollectionViewDelegate

extension CustomPhotoPickerViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == topActionCollectionView {
            handleTopActionSelection(at: indexPath)
        } else {
            handlePhotoSelection(at: indexPath)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didDeselectItemAt indexPath: IndexPath) {
        if collectionView == photoGridCollectionView {
            let asset = photos[indexPath.item]
            selectedAssets.remove(asset)
            updateDoneButtonState()
        } else if collectionView == topActionCollectionView {
            // 处理示例图片取消选择
            let imageIndex = configuration.allowsCamera ? indexPath.item - 1 : indexPath.item
            if imageIndex >= 0 && imageIndex < configuration.sampleImages.count {
                selectedSampleImages.remove(imageIndex)
                updateDoneButtonState()
            }
        }
    }
    
    private func handleTopActionSelection(at indexPath: IndexPath) {
        if configuration.allowsCamera && indexPath.item == 0 {
            // 点击相机
            openCamera()
            topActionCollectionView.deselectItem(at: indexPath, animated: true)
        } else {
            // 点击示例图片
            let imageIndex = configuration.allowsCamera ? indexPath.item - 1 : indexPath.item
            if imageIndex < configuration.sampleImages.count {
                let item = configuration.sampleImages[imageIndex]
                
                // 单选模式：直接回调并关闭
                if !configuration.allowsMultipleSelection {
                    onSampleImagesCompleted?([item])
                    dismiss(animated: true, completion: nil)
                    return
                }
                
                // 多选模式
                if selectedSampleImages.contains(imageIndex) {
                    // 取消选中
                    selectedSampleImages.remove(imageIndex)
                    topActionCollectionView.deselectItem(at: indexPath, animated: true)
                } else {
                    // 选中
                    selectedSampleImages.insert(imageIndex)
                    // 不调用 deselectItem，保持选中状态
                }
                
                // 触发即时回调
                onSampleImageSelected?(item)
                
                updateDoneButtonState()
            }
        }
    }
    
    private func handlePhotoSelection(at indexPath: IndexPath) {
        let asset = photos[indexPath.item]
        
        // 单选模式：直接回调并关闭
        if !configuration.allowsMultipleSelection {
            onPhotosSelected?([asset])
            dismiss(animated: true, completion: nil)
            return
        }
        
        // 多选模式
        if selectedAssets.contains(asset) {
            selectedAssets.remove(asset)
        } else {
            if selectedAssets.count >= configuration.maxSelectionCount {
                showAlert(
                    title: "已达到最大选择数量",
                    message: "最多只能选择 \(configuration.maxSelectionCount) 张照片"
                )
                photoGridCollectionView.deselectItem(at: indexPath, animated: true)
                return
            }
            selectedAssets.insert(asset)
        }
        
        updateDoneButtonState()
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension CustomPhotoPickerViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView,
                       layout collectionViewLayout: UICollectionViewLayout,
                       sizeForItemAt indexPath: IndexPath) -> CGSize {
        // 所有 cell 使用相同的大小计算方式
        let spacing = configuration.gridSpacing * CGFloat(configuration.numberOfColumns - 1)
        let width = (collectionView.bounds.width - spacing) / CGFloat(configuration.numberOfColumns)
        return CGSize(width: width, height: width)
    }
}
