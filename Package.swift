// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let sharedSwiftSettings: [SwiftSetting] = [
    .swiftLanguageMode(.v6)
]

let package = Package(
    name: "Nova",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v26),
        .watchOS(.v26),
        .macOS(.v26)
    ],
    products: [
        .library(
            name: "Nova",
            targets: ["NovaCore", "NovaDomain", "NovaData", "NovaNav", "NovaUI"]
        ),
        .library(name: "NovaCore", targets: ["NovaCore"]),
        .library(name: "NovaDomain", targets: ["NovaDomain"]),
        .library(name: "NovaData", targets: ["NovaData"]),
        .library(name: "NovaNav", targets: ["NovaNav"]),
        .library(name: "NovaUI", targets: ["NovaUI"]),
    ],
    targets: [
        .target(
            name: "NovaCore",
            dependencies: [],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "NovaDomain",
            dependencies: ["NovaCore"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "NovaData",
            dependencies: ["NovaDomain", "NovaCore"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "NovaNav",
            dependencies: ["NovaCore"],
            swiftSettings: sharedSwiftSettings,
        ),
        .target(
            name: "NovaUI",
            dependencies: ["NovaDomain", "NovaNav", "NovaCore"],
            swiftSettings: sharedSwiftSettings,
        ),

    ],
    swiftLanguageModes: [.v6],
)
