#!/usr/bin/env bash
# Copyright Amazon.com, Inc. or its affiliates. All Rights Reserved.
# SPDX-License-Identifier: Apache-2.0
#
# Runs the e2e tests in e2e/, a consumer Swift package that depends on the
# auth SDK the way an app does, against the live service.
#
# Usage: scripts/run-e2e.sh [version] [swift test options...]
#   version is "local" (default) to test the SDK in this checkout, "latest" to
#   test the newest released tag, or a released tag such as 1.2.0. Further
#   arguments go to `swift test`, e.g. --filter testWithApiKeySearchText.
#
# Needs API_KEY, AWS_REGION, IDENTITY_POOL_ID and TRACKER_NAME.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="${1:-local}"
shift || true

case "$VERSION" in
  local)
    unset AUTH_SDK_VERSION
    echo "Testing the auth SDK in this checkout"
    ;;
  latest)
    AUTH_SDK_VERSION="$(git ls-remote --tags --refs https://github.com/aws-geospatial/amazon-location-mobile-auth-sdk-ios.git |
      sed 's#.*refs/tags/##' | grep -E '^[0-9]+\.[0-9]+\.[0-9]+$' | sort -V | tail -n 1)"
    export AUTH_SDK_VERSION
    echo "Testing the latest released tag, $AUTH_SDK_VERSION"
    ;;
  *)
    export AUTH_SDK_VERSION="$VERSION"
    echo "Testing the released tag $AUTH_SDK_VERSION"
    ;;
esac

cd "$REPO_ROOT/e2e"
swift test "$@"
