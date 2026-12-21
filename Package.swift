// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "MKLoRaWANAISwift",
    platforms: [
        .iOS(.v18)
    ],
    products: [
        .library(
            name: "MKLoRaWANAISwift",
            targets: ["MKLoRaWANAISwift"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/SnapKit/SnapKit.git", .upToNextMajor(from: "5.6.0")),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKBaseSwiftModule.git", from: "1.1.2"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftCustomUI.git", from: "1.0.9"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKSwiftBleModule.git", from: "1.1.3"),
        .package(url: "https://github.com/MOKO-iOS-Base-Library/MKLoRaSwiftCommonModule.git", from: "1.0.0"),
        .package(url: "https://github.com/hackiftekhar/IQKeyboardManager.git", from: "6.5.9"),
    ],
    targets: [
        .target(
            name: "MKLoRaWANAISwift",
            dependencies: [
                .product(name: "SnapKit", package: "SnapKit"),
                .product(name: "MKBaseSwiftModule", package: "MKBaseSwiftModule"),
                .product(name: "MKSwiftCustomUI", package: "MKSwiftCustomUI"),
                .product(name: "MKSwiftBleModule", package: "MKSwiftBleModule"),
                .product(name: "MKLoRaSwiftCommonModule", package: "MKLoRaSwiftCommonModule"),
                .product(name: "IQKeyboardManagerSwift", package: "IQKeyboardManager"),
            ],
            path: "Sources/MKLoRaWANAISwift",
            resources: [
                .process("Assets")
            ],
            swiftSettings: [
                .define("DEBUG", .when(configuration: .debug))
            ],
            linkerSettings: [
                .linkedLibrary("sqlite3"),
                .linkedFramework("Foundation"),
                .linkedFramework("UIKit"),
                .linkedFramework("CoreBluetooth")
            ]
        ),
    ],
    swiftLanguageModes: [.v5]
)
