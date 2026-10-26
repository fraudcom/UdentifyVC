// swift-tools-version:5.8
import PackageDescription

let package = Package(
    name: "UdentifyVC",
    platforms: [
        .iOS(.v13)
    ],
    products: [
        .library(
            name: "UdentifyVC",
            targets: ["UdentifyVC"]),
    ],
    dependencies: [
        .package(url: "https://github.com/fraudcom/UdentifyCommons.git", exact: "26.4.1023-beta"),
        .package(url: "https://github.com/livekit/webrtc-xcframework.git", exact: "144.7559.3"),
    ],
    targets: [
        .binaryTarget(
            name: "UdentifyVC",
            url: "https://api.github.com/repos/fraudcom/mobile/releases/assets/677857359.zip",
            checksum: "85433504767de8e00cc9e50b1758d9c01b508a4d9c1e556547b5c78b17eda6c9"
        )
    ]
)
