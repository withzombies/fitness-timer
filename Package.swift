// swift-tools-version: 6.2
import PackageDescription

let concurrencySettings: [SwiftSetting] = [
    .defaultIsolation(nil),
    .enableUpcomingFeature("MemberImportVisibility"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("InferIsolatedConformances"),
    .unsafeFlags(["-strict-concurrency=complete", "-warnings-as-errors"]),
]

/// A portable test harness for the same sources compiled into the iOS app.
/// The app has no package dependency and no additional runtime module.
let package = Package(
    name: "FitnessTimer",
    defaultLocalization: "en",
    platforms: [.macOS(.v15)],
    targets: [
        .target(
            name: "FitnessTimer",
            path: "FitnessTimer",
            exclude: [
                "App", "Assets.xcassets", "Features", "LiveActivity", "Services", "Resources/Fonts",
                "Resources/PrivacyInfo.xcprivacy",
            ],
            sources: ["Domain", "Persistence", "Timing"],
            resources: [.process("Resources/Sounds"), .process("Resources/Localizable.xcstrings")],
            swiftSettings: concurrencySettings),
        .testTarget(name: "FitnessTimerTests", dependencies: ["FitnessTimer"], path: "FitnessTimerTests",
                    swiftSettings: concurrencySettings),
    ],
    swiftLanguageModes: [.v6])
