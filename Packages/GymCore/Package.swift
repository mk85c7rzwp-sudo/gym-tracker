// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "GymCore",
    platforms: [
        .iOS(.v18),
        .watchOS(.v11),
        .macOS(.v14)
    ],
    products: [
        .library(name: "GymCore", targets: ["GymCore"])
    ],
    targets: [
        .target(name: "GymCore"),
        .testTarget(name: "GymCoreTests", dependencies: ["GymCore"])
    ]
)
