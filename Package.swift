// swift-tools-version: 6.4
// Changed from apple/swift-system 1.9.1: the packages of rule.codes beneath it, and the platforms they need.
// ===----------------------------------------------------------------------===//
//
// This source file is part of the Swift System open source project
//
// Copyright (c) 2020 - 2024 Apple Inc. and the Swift System project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
// ===----------------------------------------------------------------------===//

import PackageDescription

struct Available {
    var name: String
    var version: String
    var osAvailability: String
    var sourceAvailability: String

    init(
        _ version: String,
        _ osAvailability: String
    ) {
        self.name = "System"
        self.version = version
        self.osAvailability = osAvailability
        self.sourceAvailability = "macOS 10.10, iOS 8.0, watchOS 2.0, tvOS 9.0, visionOS 1.0"
    }

    var swiftSetting: SwiftSetting {
        let availability = self.sourceAvailability
        return .enableExperimentalFeature(
            "AvailabilityMacro=\(self.name) \(version):\(availability)"
        )
    }
}

let availability: [Available] = [
    Available("0.0.1", "macOS 11.0, iOS 14.0, watchOS 7.0, tvOS 14.0"),

    Available("0.0.2", "macOS 12.0, iOS 15.0, watchOS 8.0, tvOS 15.0"),

    Available("0.0.3", "macOS 12.3, iOS 15.4, watchOS 8.5, tvOS 15.4"),
    Available("1.1.0", "macOS 12.3, iOS 15.4, watchOS 8.5, tvOS 15.4"),

    Available("1.1.1", "macOS 14.4, iOS 17.4, watchOS 10.4, tvOS 17.4"),
    Available("1.2.0", "macOS 14.4, iOS 17.4, watchOS 10.4, tvOS 17.4"),

    Available("1.2.1", "macOS 14.4, iOS 17.4, watchOS 10.4, tvOS 17.4"),
    Available("1.3.0", "macOS 14.4, iOS 17.4, watchOS 10.4, tvOS 17.4"),

    Available("1.3.1", "macOS 14.4, iOS 17.4, watchOS 10.4, tvOS 17.4, visionOS 1.0"),
    Available("1.3.2", "macOS 14.4, iOS 17.4, watchOS 10.4, tvOS 17.4, visionOS 1.0"),
    Available("1.4.0", "macOS 14.4, iOS 17.4, watchOS 10.4, tvOS 17.4, visionOS 1.0"),

    Available("1.7.0", "macOS 27.0, iOS 27.0, watchOS 27.0, tvOS 27.0, visionOS 27.0"),

    Available("1.9.0", "macOS 9999, iOS 9999, watchOS 9999, tvOS 9999, visionOS 9999"),

    Available("199", "macOS 9999, iOS 9999, watchOS 9999, tvOS 9999, visionOS 9999"),
]

let swiftSettingsAvailability = availability.map(\.swiftSetting)

#if SYSTEM_CI
    let swiftSettingsCI: [SwiftSetting] = [
        .unsafeFlags(["-require-explicit-availability=error"])
    ]
#else
    let swiftSettingsCI: [SwiftSetting] = []
#endif

let swiftSettings =
    swiftSettingsAvailability + swiftSettingsCI + [
        .define(
            "SYSTEM_PACKAGE_DARWIN",
            .when(platforms: [.macOS, .macCatalyst, .iOS, .watchOS, .tvOS, .visionOS])
        ),
        .define("SYSTEM_PACKAGE"),
        .define("ENABLE_MOCKING", .when(configuration: .debug)),
        .enableExperimentalFeature("Lifetimes"),
        .enableUpcomingFeature("MemberImportVisibility"),
    ]

let cSettings: [CSetting] = [
    .define("_CRT_SECURE_NO_WARNINGS", .when(platforms: [.windows]))
]

let apple: [Platform] = [.macOS, .macCatalyst, .iOS, .watchOS, .tvOS, .visionOS]

#if os(Linux)
    let filesToExclude: [String] = []
#else
    let filesToExclude = ["IORing"]
#endif

#if os(Linux)
    let testsToExclude: [String] = []
#else
    let testsToExclude = ["IORequestTests.swift", "IORingTests.swift"]
#endif

let package = Package(
    name: "apple-swift-system",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "SystemPackage", targets: ["SystemPackage"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/kernel", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(url: "https://github.com/rule-codes/string", branch: "main"),
    ],
    targets: [
        .target(
            name: "CSystem",
            dependencies: [],
            cSettings: cSettings
        ),
        .systemLibrary(
            name: "CSystemStatFS",
            path: "Sources/CSystemStatFS"
        ),
        .target(
            name: "SystemPackage",
            dependencies: [
                .target(name: "CSystem"),
                .target(name: "CSystemStatFS", condition: .when(platforms: [.linux])),
                .product(name: "Kernel", package: "kernel", condition: .when(platforms: apple + [.linux])),
                .product(name: "Kernel Completion", package: "kernel", condition: .when(platforms: [.linux])),
                .product(name: "String", package: "string", condition: .when(platforms: apple + [.linux])),
                .product(name: "Ordinal", package: "ordinal"),
                .product(name: "Path", package: "path"),
            ],
            path: "Sources/System",
            exclude: filesToExclude,
            cSettings: cSettings,
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "SystemTests",
            dependencies: [.target(name: "SystemPackage")],
            exclude: testsToExclude,
            cSettings: cSettings,
            swiftSettings: swiftSettings
        ),
        // Builds a SystemPackage consumer with MemberImportVisibility enabled.
        // Fails if a C member of a vended type is attributed to the CSystem module.
        .testTarget(
            name: "MemberImportVisibility",
            dependencies: [.target(name: "SystemPackage")],
            swiftSettings: [.enableUpcomingFeature("MemberImportVisibility")]
        ),
        .testTarget(
            name: "SystemPackage Fork Tests",
            dependencies: [.target(name: "SystemPackage")],
            path: "Fork Tests",
            swiftSettings: [
                .enableUpcomingFeature("ExistentialAny"),
                .enableUpcomingFeature("ImmutableWeakCaptures"),
                .enableUpcomingFeature("InferIsolatedConformances"),
                .enableUpcomingFeature("InternalImportsByDefault"),
                .enableUpcomingFeature("MemberImportVisibility"),
                .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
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

// The original's own target keeps the original's settings until its code is written for the stricter ones above.
for target in package.targets where target.name == "SystemPackage" {
    target.swiftSettings = swiftSettings
}
