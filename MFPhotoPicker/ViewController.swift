//
//  ViewController.swift
//  MFPhotoPicker
//
//  Created by Meiwenjie on 2025/10/18.
//

import UIKit
import Photos
import SDWebImage

class ViewController: UIViewController {
    
    // MARK: - UI Components
    
    private let slidingPanelButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("滑动面板相册", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 16
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowOpacity = 0.1
        button.layer.shadowRadius = 8
        return button
    }()
    
    private let standardButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("标准相册", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 16
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowOpacity = 0.1
        button.layer.shadowRadius = 8
        return button
    }()
    
    private let slidingPanelSingleButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("滑动面板单选", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = .systemOrange
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 16
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowOpacity = 0.1
        button.layer.shadowRadius = 8
        return button
    }()
    
    private let standardSingleButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("标准单选", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 18, weight: .semibold)
        button.backgroundColor = .systemPurple
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 16
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOffset = CGSize(width: 0, height: 4)
        button.layer.shadowOpacity = 0.1
        button.layer.shadowRadius = 8
        return button
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "MFPhotoPicker 示例"
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        label.textColor = .label
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "选择一种相册类型"
        label.font = .systemFont(ofSize: 16, weight: .regular)
        label.textAlignment = .center
        label.textColor = .secondaryLabel
        return label
    }()
    
    private let resultLabel: UILabel = {
        let label = UILabel()
        label.text = "未选择照片"
        label.font = .systemFont(ofSize: 15)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        label.numberOfLines = 0
        return label
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupActions()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(slidingPanelButton)
        view.addSubview(standardButton)
        view.addSubview(slidingPanelSingleButton)
        view.addSubview(standardSingleButton)
        view.addSubview(resultLabel)
        
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        slidingPanelButton.translatesAutoresizingMaskIntoConstraints = false
        standardButton.translatesAutoresizingMaskIntoConstraints = false
        slidingPanelSingleButton.translatesAutoresizingMaskIntoConstraints = false
        standardSingleButton.translatesAutoresizingMaskIntoConstraints = false
        resultLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            // 标题
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 60),
            
            // 副标题
            subtitleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            
            // 滑动面板按钮（多选）
            slidingPanelButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            slidingPanelButton.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -100),
            slidingPanelButton.widthAnchor.constraint(equalToConstant: 280),
            slidingPanelButton.heightAnchor.constraint(equalToConstant: 56),
            
            // 标准按钮（多选）
            standardButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            standardButton.topAnchor.constraint(equalTo: slidingPanelButton.bottomAnchor, constant: 20),
            standardButton.widthAnchor.constraint(equalToConstant: 280),
            standardButton.heightAnchor.constraint(equalToConstant: 56),
            
            // 滑动面板单选按钮
            slidingPanelSingleButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            slidingPanelSingleButton.topAnchor.constraint(equalTo: standardButton.bottomAnchor, constant: 20),
            slidingPanelSingleButton.widthAnchor.constraint(equalToConstant: 280),
            slidingPanelSingleButton.heightAnchor.constraint(equalToConstant: 56),
            
            // 标准单选按钮
            standardSingleButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            standardSingleButton.topAnchor.constraint(equalTo: slidingPanelSingleButton.bottomAnchor, constant: 20),
            standardSingleButton.widthAnchor.constraint(equalToConstant: 280),
            standardSingleButton.heightAnchor.constraint(equalToConstant: 56),
            
            // 结果标签
            resultLabel.topAnchor.constraint(equalTo: standardSingleButton.bottomAnchor, constant: 40),
            resultLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            resultLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40)
        ])
    }
    
    private func setupActions() {
        slidingPanelButton.addTarget(self, action: #selector(openSlidingPanelPicker), for: .touchUpInside)
        standardButton.addTarget(self, action: #selector(openStandardPicker), for: .touchUpInside)
        slidingPanelSingleButton.addTarget(self, action: #selector(openSlidingPanelSinglePicker), for: .touchUpInside)
        standardSingleButton.addTarget(self, action: #selector(openStandardSinglePicker), for: .touchUpInside)
    }
    
    // MARK: - Actions
    
    @objc private func openSlidingPanelPicker() {
        // 滑动面板类型 + WebP动图 + 示例图片
        let config = PhotoPickerConfiguration(
            type: .slidingPanel,
            // 使用真实的 WebP 动图 URL（来自 Cloudinary 示例）
            animatedImageURL: URL(string: "https://res.cloudinary.com/demo/image/upload/w_150,h_100,q_80/bored_animation.webp"),
            animatedImageData: nil,
            animatedImagePlaceholder: UIImage(systemName: "photo.on.rectangle.angled"),
            sampleImages: loadSampleImages(),
            maxSelectionCount: 9,
            allowsCamera: true,
            allowsMultipleSelection: true,
            numberOfColumns: 3,
            gridSpacing: 2,
            navigationTitle: nil,
            slidingPanelTopHeightRatio: 0.33,
            permissionIcon: UIImage(systemName: "photo.on.rectangle.angled"),
            permissionMessage: "需要访问您的照片",
            permissionButtonTitle: "前往设置"
        )
        
        presentPhotoPicker(with: config, type: "滑动面板")
    }
    
    @objc private func openStandardPicker() {
        // 标准类型 + 4列布局 + 示例图片
        let config = PhotoPickerConfiguration(
            type: .standard,
            animatedImageURL: nil,
            animatedImageData: nil,
            animatedImagePlaceholder: nil,
            sampleImages: loadSampleImages(),  // 添加示例图片
            maxSelectionCount: 5,
            allowsCamera: true,
            allowsMultipleSelection: true,
            numberOfColumns: 4,
            gridSpacing: 1,
            navigationTitle: "选择照片",  // 自定义标题
            slidingPanelTopHeightRatio: 0.33,
            permissionIcon: UIImage(systemName: "photo.on.rectangle.angled"),
            permissionMessage: "需要访问您的照片",
            permissionButtonTitle: "前往设置"
        )
        
        presentPhotoPicker(with: config, type: "标准")
    }
    
    @objc private func openSlidingPanelSinglePicker() {
        // 滑动面板单选模式
        let config = PhotoPickerConfiguration(
            type: .slidingPanel,
            animatedImageURL: URL(string: "https://res.cloudinary.com/demo/image/upload/w_150,h_100,q_80/bored_animation.webp"),
            animatedImageData: nil,
            animatedImagePlaceholder: UIImage(systemName: "photo.on.rectangle.angled"),
            sampleImages: loadSampleImages(),
            maxSelectionCount: 1,  // 单选
            allowsCamera: true,
            allowsMultipleSelection: false,  // 禁用多选
            numberOfColumns: 3,
            gridSpacing: 2,
            navigationTitle: nil,
            slidingPanelTopHeightRatio: 0.33,
            permissionIcon: UIImage(systemName: "photo.on.rectangle.angled"),
            permissionMessage: "需要访问您的照片",
            permissionButtonTitle: "前往设置"
        )
        
        presentPhotoPicker(with: config, type: "滑动面板单选")
    }
    
    @objc private func openStandardSinglePicker() {
        // 标准单选模式
        let config = PhotoPickerConfiguration(
            type: .standard,
            animatedImageURL: nil,
            animatedImageData: nil,
            animatedImagePlaceholder: nil,
            sampleImages: loadSampleImages(),
            maxSelectionCount: 1,  // 单选
            allowsCamera: true,
            allowsMultipleSelection: false,  // 禁用多选
            numberOfColumns: 4,
            gridSpacing: 1,
            navigationTitle: "选择一张照片",  // 自定义标题
            slidingPanelTopHeightRatio: 0.33,
            permissionIcon: UIImage(systemName: "photo.on.rectangle.angled"),
            permissionMessage: "需要访问您的照片",
            permissionButtonTitle: "前往设置"
        )
        
        presentPhotoPicker(with: config, type: "标准单选")
    }
    
    // MARK: - Helper Methods
    
    /// 加载示例图片（使用 URL 方式，支持网络图片）
    private func loadSampleImages() -> [SampleImageItem] {
        // Unsplash 示例图片 URL
        let imageURLStrings = [
            "https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400&h=300&fit=crop",  // 山景
            "https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=400&h=300&fit=crop",  // 自然
            "https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=400&h=300&fit=crop",  // 森林
            "https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=400&h=300&fit=crop",  // 花朵
            "https://images.unsplash.com/photo-1426604966848-d7adac402bff?w=400&h=300&fit=crop",  // 湖泊
            "https://images.unsplash.com/photo-1472214103451-9374bd1c798e?w=400&h=300&fit=crop"   // 日落
        ]
        
        // 转换为 URL 并创建 SampleImageItem
        let urls = imageURLStrings.compactMap { URL(string: $0) }
        return PhotoPickerConfiguration.with(urls: urls)
    }
    
    private func presentPhotoPicker(with config: PhotoPickerConfiguration, type: String) {
        let picker = CustomPhotoPickerViewController(configuration: config)
        
        // 照片选择回调
        picker.onPhotosSelected = { [weak self] assets in
            self?.handlePhotosSelected(assets, type: type)
        }
        
        // 示例图选择回调（单个选择时的即时回调）
        picker.onSampleImageSelected = { [weak self] image in
            self?.handleSampleImageSelected(image, type: type)
        }
        
        // 示例图完成回调（点击完成按钮时返回所有选中的示例图片）
        picker.onSampleImagesCompleted = { [weak self] items in
            self?.handleSampleImagesCompleted(items, type: type)
        }
        
        // 相机回调
        picker.onCameraSelected = { [weak self] in
            self?.openCamera()
        }
        
        // 取消回调
        picker.onCancel = { [weak self] in
            self?.resultLabel.text = "用户取消选择"
            print("[\(type)] 用户取消")
        }
        
        let nav = UINavigationController(rootViewController: picker)
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
    
    private func handlePhotosSelected(_ assets: [PHAsset], type: String) {
        resultLabel.text = "[\(type)] 已选择 \(assets.count) 张照片"
        
        print("[\(type)] 选择了 \(assets.count) 张照片:")
        for (index, asset) in assets.enumerated() {
            print("  照片 \(index + 1): \(asset.localIdentifier)")
            print("  - 尺寸: \(asset.pixelWidth) x \(asset.pixelHeight)")
            print("  - 文件大小: \(asset.fileSizeString)")
        }
        
        // 加载第一张照片作为示例
        if let firstAsset = assets.first {
            firstAsset.getOriginalImage { [weak self] image in
                if let image = image {
                    print("[\(type)] 获取到第一张图片，尺寸: \(image.size)")
                    // 这里可以显示图片或进行其他处理
                    DispatchQueue.main.async {
                        self?.showSuccessAlert(message: "成功获取 \(assets.count) 张照片")
                    }
                }
            }
        }
    }
    
    private func handleSampleImageSelected(_ item: SampleImageItem, type: String) {
        resultLabel.text = "[\(type)] 已选择示例图片"
        
        switch item {
        case .image(let image):
            print("[\(type)] 选择了示例图片 (UIImage)，尺寸: \(image.size)")
            
        case .url(let url):
            print("[\(type)] 选择了示例图片 (URL): \(url.absoluteString)")
        }
        
        showSuccessAlert(message: "选择了示例图片")
    }
    
    private func handleSampleImagesCompleted(_ items: [SampleImageItem], type: String) {
        resultLabel.text = "[\(type)] 完成选择 \(items.count) 张示例图片"
        print("[\(type)] 完成选择示例图片:")
        
        for (index, item) in items.enumerated() {
            switch item {
            case .image(let image):
                print("  - 图片 \(index + 1): UIImage, 尺寸: \(image.size)")
                
            case .url(let url):
                print("  - 图片 \(index + 1): URL: \(url.absoluteString)")
            }
        }
        
        showSuccessAlert(message: "完成选择 \(items.count) 张示例图片")
    }
    
    private func openCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            showAlert(title: "提示", message: "相机不可用")
            return
        }
        
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = self
        present(picker, animated: true)
    }
    
    private func showSuccessAlert(message: String) {
        let alert = UIAlertController(title: "✅ 成功", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UIImagePickerControllerDelegate

extension ViewController: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController,
                              didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true)
        
        if let image = info[.originalImage] as? UIImage {
            resultLabel.text = "已拍摄照片"
            print("拍摄照片尺寸: \(image.size)")
            showSuccessAlert(message: "成功拍摄照片")
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
        resultLabel.text = "取消拍照"
    }
}

