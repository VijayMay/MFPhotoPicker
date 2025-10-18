// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "MFPhotoPicker",
    platforms: [
        .iOS(.v14)
    ],
    products: [
        .library(
            name: "MFPhotoPicker",
            targets: ["MFPhotoPicker"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/SnapKit/SnapKit.git", from: "5.7.1"),
        .package(url: "https://github.com/SDWebImage/SDWebImage.git", from: "5.21.0"),
        .package(url: "https://github.com/SDWebImage/SDWebImageWebPCoder.git", from: "0.14.0"),
    ],
    targets: [
        .target(
            name: "MFPhotoPicker",
            dependencies: [
                "SnapKit",
                "SDWebImage",
                "SDWebImageWebPCoder"
            ],
            path: "Sources"
        ),
    ]
)
