// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "JotNetworking",
    platforms: [.macOS(.v14), .iOS(.v17)],
    targets: [
        .target(name: "JotNetworking", path: "Jot/Jot/Networking"),
        .testTarget(name: "JotNetworkingTests", dependencies: ["JotNetworking"], path: "Tests"),
    ]
)
