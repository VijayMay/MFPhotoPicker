//
//  CameraCell.swift
//  CustomPhotoPicker
//
//  Created by Meiwenjie on 2025/10/18.
//

import UIKit

/// 相机按钮Cell
class CameraCell: UICollectionViewCell {
    
    static let reuseIdentifier = "CameraCell"
    
    // MARK: - UI Components
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray6
        view.layer.cornerRadius = 0  // 与照片网格保持一致，无圆角
        return view
    }()
    
    private let cameraIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "camera.fill")
        imageView.tintColor = .label
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        contentView.addSubview(containerView)
        containerView.addSubview(cameraIconView)
        
        containerView.translatesAutoresizingMaskIntoConstraints = false
        cameraIconView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            
            cameraIconView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            cameraIconView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
            cameraIconView.widthAnchor.constraint(equalToConstant: 40),
            cameraIconView.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    // MARK: - Highlight
    
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.containerView.alpha = self.isHighlighted ? 0.6 : 1.0
            }
        }
    }
}
