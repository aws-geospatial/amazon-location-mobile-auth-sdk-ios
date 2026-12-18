// Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
// SPDX-License-Identifier: Apache-2.0

// E2E tests for the auth SDK against the live service, the way the README
// uses it: build an AuthHelper, pass its client config to an AWS SDK client,
// and make a request. They read their configuration from the environment
// (see scripts/run-e2e.sh) and fail when a value is missing.

import AmazonLocationiOSAuthSDK
import AWSGeoPlaces
import AWSLocation
import XCTest

final class AuthSdkE2ETests: XCTestCase {
    // Positions are [longitude, latitude].
    private let downtownAustin = [-97.7431, 30.2672]

    private struct MissingEnv: Error, CustomStringConvertible {
        let name: String
        var description: String { "\(name) env var must be provided" }
    }

    private func env(_ name: String) throws -> String {
        guard let value = ProcessInfo.processInfo.environment[name], !value.isEmpty else {
            throw MissingEnv(name: name)
        }
        return value
    }

    func testWithApiKeySearchText() async throws {
        let apiKey = try env("API_KEY")
        let region = try env("AWS_REGION")
        let authHelper = try await AuthHelper.withApiKey(apiKey: apiKey, region: region)
        let client = GeoPlacesClient(config: authHelper.getGeoPlacesClientConfig())

        let output = try await client.searchText(
            input: SearchTextInput(biasPosition: downtownAustin, maxResults: 5, queryText: "tacos")
        )

        XCTAssertFalse(output.resultItems?.isEmpty ?? true, "expected SearchText to return places for tacos in Austin")
    }

    func testWithIdentityPoolIdListDevicePositions() async throws {
        let identityPoolId = try env("IDENTITY_POOL_ID")
        let trackerName = try env("TRACKER_NAME")
        let authHelper = try await AuthHelper.withIdentityPoolId(identityPoolId: identityPoolId)
        let client = LocationClient(config: authHelper.getLocationClientConfig())

        // The shared tracker is read-only and may be empty, so a successful,
        // signed response is the check: an unauthenticated or unsigned request
        // throws instead.
        let output = try await client.listDevicePositions(input: ListDevicePositionsInput(trackerName: trackerName))

        XCTAssertNotNil(output.entries, "expected ListDevicePositions to return an entries list")
    }
}
