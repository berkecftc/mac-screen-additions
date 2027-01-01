// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MacScreenAdditions",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "Core"),
        .executableTarget(name: "MacScreenAdditions", dependencies: ["Core"], path: "Sources/App"),
        .testTarget(name: "CoreTests", dependencies: ["Core"]),
        .testTarget(name: "AppTests", dependencies: ["MacScreenAdditions", "Core"]),
    ]
)
