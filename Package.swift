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
        .package(url: "https://github.com/fraudcom/UdentifyCommons.git", exact: "26.3.0928"),
        .package(url: "https://github.com/livekit/webrtc-xcframework.git", exact: "144.7559.3"),
    ],
    targets: [
        .binaryTarget(
            name: "UdentifyVC",
            url: "https://api.github.com/repos/fraudcom/mobile/releases/assets/595145619.zip",
            checksum: "aafeb1047be1c2fe590a834d0cd530923089abc2ce1835f126a755dc89036329"
        )
    ]
)
