#!/bin/bash
# BlockScreen Build Script
# Builds the project using xcodebuild with temporary derived data directory
# This bypasses filesystem restrictions in sandboxed environments

set -e

SCHEME="${1:-MyApp}"
DESTINATION="${2:-generic/platform=macOS}"
CONFIG="${3:-Debug}"

echo "🔨 Building BlockScreen..."
echo "  Scheme: $SCHEME"
echo "  Destination: $DESTINATION"
echo "  Configuration: $CONFIG"
echo ""

xcodebuild build \
    -scheme "$SCHEME" \
    -destination "$DESTINATION" \
    -configuration "$CONFIG" \
    -derivedDataPath "$TMPDIR/BlockScreen-build"

echo ""
echo "✅ Build succeeded!"
echo "   Build products: $TMPDIR/BlockScreen-build/Build/Products/$CONFIG/"

# Optional: Show build output
if [ "$4" == "-v" ]; then
    echo ""
    echo "Build contents:"
    ls -la "$TMPDIR/BlockScreen-build/Build/Products/$CONFIG/" 2>/dev/null || true
fi
