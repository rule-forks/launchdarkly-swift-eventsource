// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "launchdarkly-swift-eventsource",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "LDSwiftEventSource", targets: ["LDSwiftEventSource"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/throttle", branch: "main"),
        .package(url: "https://github.com/rule-codes/whatwg-html", branch: "main"),
    ],
    targets: [
        .target(
            name: "LDSwiftEventSource",
            dependencies: [
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Throttle", package: "throttle"),
                .product(name: "WHATWG HTML", package: "whatwg-html"),
                .product(name: "WHATWG HTML Server Sent Events", package: "whatwg-html"),
            ]
        ),
        .testTarget(
            name: "LDSwiftEventSourceTests",
            dependencies: [.target(name: "LDSwiftEventSource")],
            path: "Tests",
            exclude: ["LDSwiftEventSource Fork Tests", "Same Input"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "LDSwiftEventSource Fork Tests",
            dependencies: [.target(name: "LDSwiftEventSource")]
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
