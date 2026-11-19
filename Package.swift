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
        .package(url: "https://github.com/fraudcom/UdentifyCommons.git", exact: "26.4.1119-beta"),
        .package(url: "https://github.com/livekit/webrtc-xcframework.git", exact: "144.7559.3"),
    ],
    targets: [
        .binaryTarget(
            name: "UdentifyVC",
            url: "https://api.github.com/repos/fraudcom/mobile/releases/assets/768244313.zip",
            checksum: "1ccf8d0ec266b1df4429e019eb2851f8b713f7d3e2e91f329af7b9a851cce69e"
        )
    ]
)
