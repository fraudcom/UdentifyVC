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
            targets: ["UdentifyVC", "RustLiveKitFFI", "UdentifyVCDependencies"]),
    ],
    dependencies: [
        .package(url: "https://github.com/fraudcom/UdentifyCommons.git", exact: "26.4.1130-beta"),
        .package(url: "https://github.com/livekit/webrtc-xcframework.git", exact: "150.7871.4"),
    ],
    targets: [
        .binaryTarget(
            name: "UdentifyVC",
            url: "https://api.github.com/repos/fraudcom/mobile/releases/assets/812819182.zip",
            checksum: "14077f7c5aad37f6d5cb2104680366525b51bdf24f9f406fac747f699be90cb2"
        ),
        // The LiveKit Swift SDK is compiled into UdentifyVC. The two LiveKit binaries it loads at
        // runtime, RustLiveKitFFI and LiveKitWebRTC, come with this package at the versions
        // UdentifyVC was built against.
        .binaryTarget(
            name: "RustLiveKitFFI",
            url: "https://github.com/livekit/livekit-uniffi-xcframework/releases/download/0.13.1/RustLiveKitFFI.xcframework.zip",
            checksum: "9c6fca694df24f1206897c5787c001120c27e03a2b28688af76c83ea79a45805"
        ),
        // A binary target cannot declare dependencies, so this source target carries LiveKitWebRTC.
        .target(
            name: "UdentifyVCDependencies",
            dependencies: [
                .product(name: "LiveKitWebRTC", package: "webrtc-xcframework")
            ],
            path: "Sources/UdentifyVCDependencies"
        ),
    ]
)
