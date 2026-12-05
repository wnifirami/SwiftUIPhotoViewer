// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SwiftUIPhotoViewer",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "SwiftUIPhotoViewer", targets: ["SwiftUIPhotoViewer"]),
    ],
    targets: [
        .target(name: "SwiftUIPhotoViewer", path: "Sources/SwiftUIPhotoViewer"),
        .testTarget(name: "SwiftUIPhotoViewerTests", dependencies: ["SwiftUIPhotoViewer"], path: "SwiftUIPhotoViewerTests"),
    ]
)
