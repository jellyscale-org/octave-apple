// swift-tools-version: 6.3
import PackageDescription

// The design language's component rules. No platform APIs: it builds on Linux too.
let package = Package(
    name: "DesignLanguage",
    platforms: [.iOS("26.0"), .tvOS("26.0"), .macOS("26.0")],
    products: [.library(name: "DesignLanguage", targets: ["DesignLanguage"])],
    targets: [
        .target(name: "DesignLanguage", swiftSettings: [.treatAllWarnings(as: .error)]),
        .testTarget(
            name: "DesignLanguageTests",
            dependencies: ["DesignLanguage"],
            swiftSettings: [.treatAllWarnings(as: .error)]
        ),
    ]
)
