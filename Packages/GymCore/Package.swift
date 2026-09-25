// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "GymCore",
    platforms: [
        .iOS(.v18),
        .macOS(.v14)
    ],
    products: [
        .library(name: "GymCore", targets: ["GymCore"])
    ],
    targets: [
        .target(name: "GymCore"),
        // Outil de développement (non utilisé par l'app) : génère docs/EXERCISE_LIBRARY.md.
        .executableTarget(name: "ExerciseLibraryDoc", dependencies: ["GymCore"]),
        .testTarget(name: "GymCoreTests", dependencies: ["GymCore"])
    ],
    swiftLanguageModes: [.v5]
)
