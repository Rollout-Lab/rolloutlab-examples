// swift-tools-version:5.9
import Foundation
import PackageDescription

// Inside the Rollout Lab monorepo the example builds against the SDK source next door; everywhere else it uses the
// published package, the way your app would.
let local = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../packages/rolloutlab-swift/Package.swift")
let sdk: Package.Dependency = FileManager.default.fileExists(atPath: local.path)
    ? .package(path: "../../packages/rolloutlab-swift")
    : .package(url: "https://github.com/Rollout-Lab/rolloutlab-swift", from: "0.1.0")

let package = Package(
    name: "RolloutLabExample",
    platforms: [.macOS(.v12)],
    dependencies: [sdk],
    targets: [
        .executableTarget(name: "Demo", dependencies: [.product(name: "RolloutLab", package: "rolloutlab-swift")])
    ]
)
