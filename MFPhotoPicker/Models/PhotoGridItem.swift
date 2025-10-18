//
//  PhotoGridItem.swift
//  MFPhotoPicker
//
//  Created by Meiwenjie on 2025/10/18.
//

import Photos
import UIKit

/// 照片网格项类型
enum PhotoGridItem {
    case camera                      // 相机
    case sampleImage(SampleImageItem, index: Int)  // 示例图片
    case photo(PHAsset)             // 系统照片
}
