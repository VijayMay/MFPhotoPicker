//
//  PhotoPermissionManager.swift
//  CustomPhotoPicker
//
//  Created by Meiwenjie on 2025/10/18.
//

import Photos
import UIKit

/// 相册权限管理器
class PhotoPermissionManager {
    
    static let shared = PhotoPermissionManager()
    
    private init() {}
    
    // MARK: - Public Methods
    
    /// 检查当前权限状态
    func checkPermission() -> PermissionStatus {
        let status = PHPhotoLibrary.authorizationStatus()
        return convertStatus(status)
    }
    
    /// 请求相册权限
    func requestPermission(completion: @escaping (PermissionStatus) -> Void) {
        PHPhotoLibrary.requestAuthorization { status in
            DispatchQueue.main.async {
                completion(self.convertStatus(status))
            }
        }
    }
    
    /// 打开系统设置页面
    func openSettings() {
        guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else {
            return
        }
        
        if UIApplication.shared.canOpenURL(settingsURL) {
            UIApplication.shared.open(settingsURL, options: [:], completionHandler: nil)
        }
    }
    
    // MARK: - Private Methods
    
    private func convertStatus(_ status: PHAuthorizationStatus) -> PermissionStatus {
        switch status {
        case .authorized:
            return .authorized
        case .limited:
            return .limited
        case .denied, .restricted:
            return .denied
        case .notDetermined:
            return .notDetermined
        @unknown default:
            return .notDetermined
        }
    }
}
