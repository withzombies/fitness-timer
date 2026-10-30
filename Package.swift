// swift-tools-version: 6.0
import PackageDescription

/// A portable test harness for the same sources compiled into the iOS app.
/// The app has no package dependency and no additional runtime module.
let package = Package(
    name: "FitnessTimer",
    platforms: [.macOS(.v15)],
    targets: [
        .target(
            name: "FitnessTimer",
            path: "FitnessTimer",
            exclude: ["App", "Assets.xcassets", "Features", "Services", "Resources/Fonts"],
            sources: ["Domain", "Timing"],
            resources: [.process("Resources/Sounds")],
            swiftSettings: [.unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"])]),
        .testTarget(name: "FitnessTimerTests", dependencies: ["FitnessTimer"], path: "FitnessTimerTests"),
    ],
    swiftLanguageModes: [.v6])
