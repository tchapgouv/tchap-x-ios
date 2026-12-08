// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "Compound",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "Compound", targets: ["Compound"])
    ],
    dependencies: [
<<<<<<< HEAD
// Use the Github hosted version of Tchap Compound-design--tokens
//      .package(url: "https://github.com/element-hq/compound-design-tokens", exact: "11.3.1"),
        .package(url: "https://github.com/tchapgouv/compound-design-tokens", revision: "78340dddf04ca6e8e4aa2d1a5a1554f4dffda416"),
// Use the local version of Tchap Compound-design--tokens
//        .package(path: "../../tchap-x-compound/compound-design-tokens"),
        .package(url: "https://github.com/siteline/SwiftUI-Introspect", from: "27.1.0"),
        .package(url: "https://github.com/SFSafeSymbols/SFSafeSymbols", from: "7.0.0"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.6")
=======
        .package(url: "https://github.com/element-hq/compound-design-tokens", exact: "11.3.1"),
        // .package(path: "../../compound-design-tokens"),
        .package(url: "https://github.com/siteline/SwiftUI-Introspect", exact: "27.1.0"),
        .package(url: "https://github.com/SFSafeSymbols/SFSafeSymbols", exact: "7.0.0"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.7")
>>>>>>> release/26.12.0
    ],
    targets: [
        .target(
            name: "Compound",
            dependencies: [
                .product(name: "CompoundDesignTokens", package: "compound-design-tokens"),
                .product(name: "SwiftUIIntrospect", package: "SwiftUI-Introspect"),
                .product(name: "SFSafeSymbols", package: "SFSafeSymbols")
            ],
            swiftSettings: [
                .defaultIsolation(MainActor.self)
            ]
        ),
        .testTarget(
            name: "CompoundTests",
            dependencies: [
                "Compound",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing")
            ],
            exclude: [
                "__Snapshots__"
            ],
            swiftSettings: [
                .defaultIsolation(MainActor.self)
            ]
        )
    ]
)
