// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "HelloSwiftUI",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        // An xtool project should contain exactly one library product,
        // representing the main app.
        .library(
            name: "HelloSwiftUI",
            targets: ["HelloSwiftUI"]
        ),
    ],
    targets: [
        .target(
            name: "HelloSwiftUI",
            resources: [.process("Resources")]
        ),
    ]
)
