// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-8422",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 8422", targets: ["IETF RFC 8422"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5246", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9846", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main", traits: ["Serializer"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 8422",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 5246", package: "ietf-rfc-5246"),
                .product(name: "IETF RFC 9846", package: "ietf-rfc-9846"),
                .product(name: "Binary", package: "binary"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 8422 Tests",
            dependencies: [
                .target(name: "IETF RFC 8422"),
                .product(name: "IETF RFC 5246", package: "ietf-rfc-5246"),
                .product(name: "IETF RFC 9846", package: "ietf-rfc-9846"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
