// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CaiIsle",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "AITrafficLightCore",
            targets: ["AITrafficLightCore"]
        ),
        .executable(
            name: "CaiIsle",
            targets: ["CaiIsle"]
        )
    ],
    targets: [
        .target(
            name: "AITrafficLightCore",
            path: "Sources/AITrafficLightCore",
            linkerSettings: [
                .linkedLibrary("sqlite3")
            ]
        ),
        .executableTarget(
            name: "CaiIsle",
            dependencies: ["AITrafficLightCore"],
            path: "Sources/AITrafficLightApp",
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "AITrafficLightTests",
            dependencies: ["AITrafficLightCore"],
            path: "Tests/AITrafficLightTests"
        )
    ]
)
