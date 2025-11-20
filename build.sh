#!/bin/bash

# Build script for ScreenClear
# Usage: ./build.sh

set -e

echo "🔨 Building ScreenClear..."

cd ScreenClear

# Clean previous builds
rm -rf build

# Build archive
echo "📦 Creating archive..."
xcodebuild -scheme ScreenClear \
  -configuration Release \
  -archivePath ./build/ScreenClear.xcarchive \
  archive

# Export app
echo "📤 Exporting app..."
xcodebuild -exportArchive \
  -archivePath ./build/ScreenClear.xcarchive \
  -exportPath ./build \
  -exportOptionsPlist ExportOptions.plist

# Create ZIP
echo "🗜️  Creating ZIP..."
cd build
zip -r ScreenClear.zip ScreenClear.app

# Calculate SHA256
echo ""
echo "✅ Build complete!"
echo ""
echo "📍 Location: $(pwd)/ScreenClear.zip"
echo "🔑 SHA256:"
shasum -a 256 ScreenClear.zip

cd ../..
