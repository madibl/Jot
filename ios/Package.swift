// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "JotNetworking",
    platforms: [.macOS(.v14), .iOS(.v17)],
    targets: [
        .target(
            name: "JotCore",
            path: "Jot/Jot",
            exclude: ["App", "Assets.xcassets", "Networking", "Features/Scratchpad/ScratchpadView.swift"],
            sources: ["Domain", "Features/Scratchpad"]
        ),
        .testTarget(name: "JotDomainTests", dependencies: ["JotCore"], path: "DomainTests"),
        .testTarget(name: "ScratchpadTests", dependencies: ["JotCore"], path: "ScratchpadTests"),
        .target(name: "JotNetworking", path: "Jot/Jot/Networking"),
        .testTarget(name: "JotNetworkingTests", dependencies: ["JotNetworking"], path: "Tests"),
    ]
)
