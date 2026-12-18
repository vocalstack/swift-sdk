// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "VocalStack",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        .library(name: "VocalStack", targets: ["VocalStack"]),
        .library(name: "VocalStackMic", targets: ["VocalStackMic"]),
    ],
    targets: [
        .target(name: "VocalStack", swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]),
        .target(name: "VocalStackMic", dependencies: ["VocalStack"], swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]),
        .testTarget(name: "VocalStackTests", dependencies: ["VocalStack", "VocalStackMic"]),
    ]
)
