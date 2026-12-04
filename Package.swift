// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "version",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Version", targets: ["Version"]),

        .library(name: "Version Foundation Integration", targets: ["Version Foundation Integration"]),
        .library(name: "Version Test Support", targets: ["Version Test Support"]),
        .library(name: "Version Carrier", targets: ["Version Carrier"]),
    ],
    traits: [
        .trait(name: "Carrier", description: "Carrier integration"),
        .trait(name: "Calendar", description: "Calendar integration"),
        .trait(name: "Parser", description: "Parser integration", enabledTraits: ["Bytes"]),
        .trait(name: "Serializer", description: "Serializer integration", enabledTraits: ["Bytes"]),
        .trait(name: "Bytes", description: "Shared byte representation for parsing and serialization"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/calendar", branch: "main", traits: [.trait(name: "Gregorian", condition: .when(traits: ["Calendar"]))]),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/parser", branch: "main"),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: [.trait(name: "Parser", condition: .when(traits: ["Parser"]))]),
        .package(url: "https://github.com/rule-codes/checkpoint", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main", traits: [.trait(name: "Collection", condition: .when(traits: ["Parser"]))]),
        .package(url: "https://github.com/rule-codes/iterator", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/text", branch: "main"),
        .package(url: "https://github.com/rule-codes/serializer", branch: "main"),
        .package(url: "https://github.com/rule-codes/carrier", branch: "main"),
    ],
    targets: [
        .target(
            name: "Version",
            dependencies: [
                .product(name: "Calendar Gregorian", package: "calendar", condition: .when(traits: ["Calendar"])),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Bytes", "Parser", "Serializer"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Parser"])),
                .product(name: "ASCII", package: "ascii", condition: .when(traits: ["Parser"])),
                .product(name: "Checkpoint", package: "checkpoint", condition: .when(traits: ["Parser"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Parser"])),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Parser"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Parser"])),
                .product(name: "Text", package: "text", condition: .when(traits: ["Parser"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Serializer"])),
            ],
            path: "Sources/Version"
        ),

        .target(
            name: "Version Foundation Integration",
            dependencies: [
                .target(name: "Version")
            ],
            path: "Sources/Version Foundation Integration"
        ),
        .target(
            name: "Version Test Support",
            dependencies: [
                .target(name: "Version")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Version Tests",
            dependencies: [
                .target(name: "Version"),
                .target(name: "Version Test Support"),
            ],
            path: "Tests/Version Tests"
        ),
        .testTarget(
            name: "Version Calendar Parser Tests",
            dependencies: [
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Parser"])),
                .product(name: "Calendar Gregorian", package: "calendar", condition: .when(traits: ["Calendar"])), .target(name: "Version"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Parser"])), .product(name: "Parser", package: "parser", condition: .when(traits: ["Parser"])),
                .product(name: "ASCII", package: "ascii", condition: .when(traits: ["Parser"])), .product(name: "Checkpoint", package: "checkpoint", condition: .when(traits: ["Parser"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Parser"])), .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Parser"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Parser"])), .product(name: "Text", package: "text", condition: .when(traits: ["Parser"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Parser"])),
            ],
            path: "Tests/Version Calendar Parser Tests"
        ),
        .target(
            name: "Version Carrier",
            dependencies: [
                .target(name: "Version"),
                .product(name: "Carrier", package: "carrier", condition: .when(traits: ["Carrier"])),
            ]
        ),
        .testTarget(
            name: "Version Carrier Tests",
            dependencies: [
                .target(name: "Version Carrier"),
                .target(name: "Version"),
                .product(name: "Carrier", package: "carrier", condition: .when(traits: ["Carrier"])),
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
