// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "JotNetworking",
    platforms: [.macOS(.v14), .iOS(.v17)],
    targets: [
        .target(name: "JotDomain", path: "Jot/Jot/Domain"),
        .testTarget(name: "JotDomainTests", dependencies: ["JotDomain"], path: "DomainTests"),
        .target(name: "Scratchpad", path: "Jot/Jot/Features/Scratchpad", exclude: ["ScratchpadView.swift"]),
        .testTarget(name: "ScratchpadTests", dependencies: ["Scratchpad"], path: "ScratchpadTests"),
        .target(name: "JotNetworking", path: "Jot/Jot/Networking"),
        .testTarget(name: "JotNetworkingTests", dependencies: ["JotNetworking"], path: "Tests"),
    ]
)
