// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PolitePing",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(name: "PolitePing", targets: ["PolitePing"])
    ],
    targets: [
        .target(name: "PolitePing"),
        .testTarget(name: "PolitePingTests", dependencies: ["PolitePing"])
    ]
)
