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
        .library(name: "Version Calendar", targets: ["Version Calendar"]),
        .library(name: "Version Carrier", targets: ["Version Carrier"]),
    ],
    traits: [
        .trait(name: "Carrier", description: "Carrier integration"),
        .trait(name: "Calendar", description: "Calendar integration"),
        .trait(name: "Parser", description: "Parser integration", enabledTraits: ["Bytes"]),
        .trait(name: "Serializer", description: "Serializer integration", enabledTraits: ["Bytes"]),
        .trait(name: "Bytes", description: "Shared byte representation for parsing and serialization"),
        .trait(name: "Coder", description: "Versions as coder's Textual, which states their text for every format", enabledTraits: ["Parser"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/calendar", branch: "main", traits: [.trait(name: "Gregorian", condition: .when(traits: ["Calendar"]))]),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/parser", branch: "main"),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: [.trait(name: "Parser", condition: .when(traits: ["Parser"]))]),
        .package(url: "https://github.com/rule-codes/checkpoint", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main", traits: [.trait(name: "Collection", condition: .when(traits: ["Parser"]))]),
        .package(url: "https://github.com/rule-codes/iterator", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/text", branch: "main"),
        .package(url: "https://github.com/rule-codes/serializer", branch: "main"),
        .package(url: "https://github.com/rule-codes/carrier", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/random", branch: "main"),
    ],
    targets: [
        .target(
            name: "Version",
            dependencies: [
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Parser", package: "parser"),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Text", package: "text"),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Serializer"])),
                .product(name: "Product Macro", package: "product"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
            ],
            path: "Sources/Version"
        ),
        .testTarget(
            name: "Version Tests",
            dependencies: [
                .target(name: "Version"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Parser", "Serializer"])),
                .product(name: "Text", package: "text", condition: .when(traits: ["Parser", "Serializer"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Parser", "Serializer"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Parser", "Serializer"])),
                .product(name: "Random", package: "random"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Coder"])),
            ],
            path: "Tests/Version Tests"
        ),
        .target(
            name: "Version Calendar",
            dependencies: [
                .target(name: "Version"),
                .product(name: "Calendar Gregorian", package: "calendar", condition: .when(traits: ["Calendar"])),
                .product(name: "Tagged", package: "tagged", condition: .when(traits: ["Calendar"])),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Calendar"])),
                .product(name: "Parser", package: "parser", condition: .when(traits: ["Calendar"])),
                .product(name: "ASCII", package: "ascii", condition: .when(traits: ["Calendar"])),
                .product(name: "Checkpoint", package: "checkpoint", condition: .when(traits: ["Calendar"])),
                .product(name: "Cursor", package: "cursor", condition: .when(traits: ["Calendar"])),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Calendar"])),
                .product(name: "Text", package: "text", condition: .when(traits: ["Calendar"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Calendar"])),
            ]
        ),
        .testTarget(
            name: "Version Calendar Tests",
            dependencies: [
                .target(name: "Version Calendar"),
                .target(name: "Version"),
                .product(name: "Calendar Gregorian", package: "calendar", condition: .when(traits: ["Calendar"])),
                .product(name: "Byte", package: "byte"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Text", package: "text", condition: .when(traits: ["Calendar", "Parser", "Serializer"])),
                .product(name: "Ordinal", package: "ordinal", condition: .when(traits: ["Calendar", "Parser"])),
                .product(name: "Serializer", package: "serializer", condition: .when(traits: ["Calendar", "Serializer"])),
            ]
        ),
        .target(
            name: "Version Carrier",
            dependencies: [
                .target(name: "Version"),
                .target(name: "Version Calendar", condition: .when(traits: ["Calendar"])),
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
