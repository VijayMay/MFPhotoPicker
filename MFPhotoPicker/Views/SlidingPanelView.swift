//
//  SlidingPanelView.swift
//  CustomPhotoPicker
//
//  Created by Meiwenjie on 2025/10/18.
//

import UIKit

/// 可滑动面板视图
class SlidingPanelView: UIView {
    
    // MARK: - Types
    
    enum PanelState {
        case collapsed    // 折叠状态
        case partial      // 部分展开（默认）
        case expanded     // 完全展开
    }
    
    // MARK: - Properties
    
    private(set) var currentState: PanelState = .partial
    
    private var topConstraint: NSLayoutConstraint?
    private var panGestureRecognizer: UIPanGestureRecognizer!
    
    private let animationDuration: TimeInterval = 0.3
    private let springDamping: CGFloat = 0.8
    
    var onStateChanged: ((PanelState) -> Void)?
    
    /// 顶部区域高度比例（从外部传入）
    var topHeightRatio: CGFloat = 0.33
    
    // 状态对应的位置
    private var collapsedOffset: CGFloat {
        // 不允许折叠，最小位置就是 partial
        return partialOffset
    }
    
    private var partialOffset: CGFloat {
        // 获取父视图的顶部区域高度（动图区域）
        if let superview = superview {
            return superview.bounds.height * topHeightRatio
        }
        return bounds.height * 0.4
    }
    
    private var expandedOffset: CGFloat {
        // 最大展开到安全距离下面 20px
        if #available(iOS 11.0, *) {
            // 从父视图或窗口获取正确的安全距离
            let topInset = window?.safeAreaInsets.top ?? superview?.safeAreaInsets.top ?? 0
            return topInset + 20
        } else {
            return 20
        }
    }
    
    // MARK: - UI Components
    
    private let handleBar: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray3
        view.layer.cornerRadius = 2.5
        return view
    }()
    
    let contentView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        return view
    }()
    
    // 顶部工具栏（多选模式）
    private let toolbarView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBackground
        return view
    }()
    
    let cancelButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("取消", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16)
        return button
    }()
    
    let doneButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("完成", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        return button
    }()
    
    let albumSelectorButton: AlbumSelectorButton = {
        let button = AlbumSelectorButton()
        return button
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupGesture()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
        setupGesture()
    }
    
    // MARK: - Setup
    
    private func setupUI() {
        backgroundColor = .systemBackground
        layer.cornerRadius = 16
        layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.1
        layer.shadowOffset = CGSize(width: 0, height: -2)
        layer.shadowRadius = 8
        
        addSubview(contentView)
        addSubview(handleBar)
        addSubview(toolbarView)
        
        toolbarView.addSubview(cancelButton)
        toolbarView.addSubview(albumSelectorButton)
        toolbarView.addSubview(doneButton)
        
        handleBar.translatesAutoresizingMaskIntoConstraints = false
        toolbarView.translatesAutoresizingMaskIntoConstraints = false
        cancelButton.translatesAutoresizingMaskIntoConstraints = false
        albumSelectorButton.translatesAutoresizingMaskIntoConstraints = false
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            handleBar.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            handleBar.centerXAnchor.constraint(equalTo: centerXAnchor),
            handleBar.widthAnchor.constraint(equalToConstant: 40),
            handleBar.heightAnchor.constraint(equalToConstant: 5),
            
            toolbarView.topAnchor.constraint(equalTo: handleBar.bottomAnchor, constant: 8),
            toolbarView.leadingAnchor.constraint(equalTo: leadingAnchor),
            toolbarView.trailingAnchor.constraint(equalTo: trailingAnchor),
            toolbarView.heightAnchor.constraint(equalToConstant: 44),
            
            cancelButton.leadingAnchor.constraint(equalTo: toolbarView.leadingAnchor, constant: 16),
            cancelButton.centerYAnchor.constraint(equalTo: toolbarView.centerYAnchor),
            
            albumSelectorButton.centerXAnchor.constraint(equalTo: toolbarView.centerXAnchor),
            albumSelectorButton.centerYAnchor.constraint(equalTo: toolbarView.centerYAnchor),
            
            doneButton.trailingAnchor.constraint(equalTo: toolbarView.trailingAnchor, constant: -16),
            doneButton.centerYAnchor.constraint(equalTo: toolbarView.centerYAnchor),
            
            contentView.topAnchor.constraint(equalTo: toolbarView.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
    
    /// 配置工具栏显示模式
    func configureToolbar(isMultipleSelection: Bool) {
        if isMultipleSelection {
            // 多选模式：显示取消、相册选择、完成
            cancelButton.isHidden = false
            doneButton.isHidden = false
            albumSelectorButton.isHidden = false
        } else {
            // 单选模式：只显示相册选择按钮
            cancelButton.isHidden = true
            doneButton.isHidden = true
            albumSelectorButton.isHidden = false
        }
    }
    
    private func setupGesture() {
        panGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        panGestureRecognizer.delegate = self
        addGestureRecognizer(panGestureRecognizer)
    }
    
    // MARK: - Public Methods
    
    func setState(_ state: PanelState, animated: Bool = true) {
        currentState = state
        
        let offset: CGFloat
        switch state {
        case .collapsed:
            offset = collapsedOffset
        case .partial:
            offset = partialOffset
        case .expanded:
            offset = expandedOffset
        }
        
        updatePosition(offset: offset, animated: animated)
        onStateChanged?(state)
    }
    
    // MARK: - Private Methods
    
    private func updatePosition(offset: CGFloat, animated: Bool) {
        guard let constraint = topConstraint else { return }
        
        constraint.constant = offset
        
        if animated {
            UIView.animate(
                withDuration: animationDuration,
                delay: 0,
                usingSpringWithDamping: springDamping,
                initialSpringVelocity: 0,
                options: .curveEaseInOut,
                animations: {
                    self.superview?.layoutIfNeeded()
                },
                completion: nil
            )
        } else {
            superview?.layoutIfNeeded()
        }
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard let constraint = topConstraint else { return }
        
        let translation = gesture.translation(in: superview)
        let velocity = gesture.velocity(in: superview)
        
        switch gesture.state {
        case .changed:
            let newConstant = constraint.constant + translation.y
            let minOffset = expandedOffset  // 最小（最上面）
            let maxOffset = partialOffset   // 最大（不能往下滑）
            
            // 限制滑动范围：只能在 expanded 和 partial 之间
            constraint.constant = max(minOffset, min(maxOffset, newConstant))
            gesture.setTranslation(.zero, in: superview)
            
        case .ended:
            let currentOffset = constraint.constant
            
            // 根据速度和位置决定最终状态（只有 expanded 和 partial 两种状态）
            let targetState: PanelState
            
            if velocity.y < -500 {
                // 快速向上滑动 → 展开
                targetState = .expanded
            } else if velocity.y > 500 {
                // 快速向下滑动 → 部分展开
                targetState = .partial
            } else {
                // 根据位置判断
                let threshold = (expandedOffset + partialOffset) / 2
                
                if currentOffset < threshold {
                    targetState = .expanded
                } else {
                    targetState = .partial
                }
            }
            
            setState(targetState, animated: true)
            
        default:
            break
        }
    }
    
    // MARK: - Layout
    
    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        
        guard let superview = superview else { return }
        
        translatesAutoresizingMaskIntoConstraints = false
        
        topConstraint = topAnchor.constraint(equalTo: superview.topAnchor, constant: partialOffset)
        
        NSLayoutConstraint.activate([
            topConstraint!,
            leadingAnchor.constraint(equalTo: superview.leadingAnchor),
            trailingAnchor.constraint(equalTo: superview.trailingAnchor),
            heightAnchor.constraint(equalTo: superview.heightAnchor)
        ])
    }
}

// MARK: - UIGestureRecognizerDelegate

extension SlidingPanelView: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer,
                          shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return false
    }
}
