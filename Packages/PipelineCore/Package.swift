// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PipelineCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v13)
    ],
    products: [
        .library(name: "PipelineCore", targets: ["PipelineCore"])
    ],
    targets: [
        .target(name: "PipelineCore"),
        .testTarget(
            name: "PipelineCoreTests",
            dependencies: ["PipelineCore"]
        )
    ]
)
