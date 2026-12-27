#!/usr/bin/env bash
set -euo pipefail

# Bootstrap AppsFlyerSDK/PurchaseConnector-Strict (one-time).
# Prerequisites:
#   1. Empty public repo AppsFlyerSDK/PurchaseConnector-Strict already exists
#      (EMU accounts often cannot create org repos via API — create in the UI).
#   2. gh auth with push access to that repo.
#   3. On the main PC repo, add Actions secret PC_STRICT_TOKEN (same scopes as
#      PC_DYNAMIC_TOKEN: contents + PRs + releases on PurchaseConnector-Strict).
#
# Usage (from PC repo root):
#   ./scripts/bootstrap-strict-spm-repo.sh [version]
# Default version: 7.1.0

VERSION="${1:-7.1.0}"
REPO="AppsFlyerSDK/PurchaseConnector-Strict"
ZIP_URL="https://github.com/AppsFlyerSDK/appsflyer-apple-purchase-connector/releases/download/${VERSION}/purchase-connector-static.xcframework.zip"
WORK=$(mktemp -d)
ZIP="${WORK}/purchase-connector-static.xcframework.zip"

echo "Downloading ${ZIP_URL}"
curl -fsSL -o "${ZIP}" "${ZIP_URL}"
CHECKSUM=$(swift package compute-checksum "${ZIP}")
echo "Checksum: ${CHECKSUM}"

cd "${WORK}"
git init -b main
cat > Package.swift <<EOF
// swift-tools-version:5.6
import PackageDescription

let package = Package(
    name: "PurchaseConnector-Strict",
    platforms: [
        .iOS(.v12)
    ],
    products: [
        .library(
            name: "PurchaseConnector-Strict",
            targets: ["PurchaseConnector"])
    ],
    dependencies: [
        .package(url: "https://github.com/AppsFlyerSDK/AppsFlyerFramework-Strict.git", exact: "${VERSION}")
    ],
    targets: [
        .binaryTarget(
            name: "PurchaseConnector",
            url: "${ZIP_URL}",
            checksum: "${CHECKSUM}"
        )
    ]
)
EOF

cat > README.md <<'EOF'
# PurchaseConnector-Strict

SPM package for the statically linked Purchase Connector with a hard dependency on [AppsFlyerFramework-Strict](https://github.com/AppsFlyerSDK/AppsFlyerFramework-Strict) (no IDFA).

Add this package in Xcode and link the `PurchaseConnector-Strict` product. Keep using `import PurchaseConnector` and `import AppsFlyerLib`.

Integration guide: https://github.com/AppsFlyerSDK/appsflyer-apple-purchase-connector
EOF

git add Package.swift README.md
git -c user.name='github-actions' -c user.email='actions@github.com' \
  commit -m "chore: seed PurchaseConnector-Strict for ${VERSION}"
git remote add origin "https://github.com/${REPO}.git"
git push -u origin main
git tag "${VERSION}" -m "Release ${VERSION}"
git push origin "${VERSION}"

echo "✅ Seeded ${REPO} at ${VERSION}"
echo "Next: ensure PC_STRICT_TOKEN exists on appsflyer-apple-purchase-connector"
