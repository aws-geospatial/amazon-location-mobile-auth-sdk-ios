// swift-tools-version: 5.8

// Consumer package for the e2e tests. It depends on the auth SDK the way an
// app does, so the tests exercise the SDK as customers get it:
//
//   - AUTH_SDK_VERSION unset: the SDK in the parent folder (this commit), for
//     the release gate and local runs.
//   - AUTH_SDK_VERSION=<x.y.z>: that released tag from GitHub, for the
//     post-release check and the daily canary.

import Foundation
import PackageDescription

let sdkVersion = ProcessInfo.processInfo.environment["AUTH_SDK_VERSION"].flatMap { $0.isEmpty ? nil : $0 }
let authSdk: Package.Dependency = sdkVersion.map {
    .package(url: "https://github.com/aws-geospatial/amazon-location-mobile-auth-sdk-ios.git", exact: Version($0)!)
} ?? .package(name: "AmazonLocationiOSAuthSDK", path: "..")

let package = Package(
    name: "AuthSdkE2E",
    platforms: [.macOS(.v12)],
    dependencies: [
        authSdk,
        .package(url: "https://github.com/awslabs/aws-sdk-swift", from: "1.6.37"),
    ],
    targets: [
        .testTarget(
            name: "AuthSdkE2ETests",
            dependencies: [
                .product(name: "AmazonLocationiOSAuthSDK", package: sdkVersion == nil ? "AmazonLocationiOSAuthSDK" : "amazon-location-mobile-auth-sdk-ios"),
                .product(name: "AWSGeoPlaces", package: "aws-sdk-swift"),
                .product(name: "AWSLocation", package: "aws-sdk-swift"),
            ]
        ),
    ]
)
