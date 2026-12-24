// swift-tools-version: 6.3
import PackageDescription

// The server contract's models. No requests, platform APIs or credentials.
let package = Package(
    name: "Contract",
    platforms: [.iOS("26.0"), .tvOS("26.0"), .macOS("26.0")],
    products: [.library(name: "Contract", targets: ["Contract"])],
    targets: [
        .target(name: "Contract", swiftSettings: [.treatAllWarnings(as: .error)]),
        .testTarget(name: "ContractTests", dependencies: ["Contract"], swiftSettings: [.treatAllWarnings(as: .error)]),
    ]
)
