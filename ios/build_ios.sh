#!/bin/bash
# Build script for iOS BiometricExtension library
# This script builds the static library for iOS

echo "Building BiometricExtension for iOS..."

# Create build directory
mkdir -p build

# Build for device (ARM64)
echo "Building for ARM64 (device)..."
xcodebuild -project BiometricExtension.xcodeproj \
           -scheme BiometricExtension \
           -configuration Release \
           -sdk iphoneos \
           ARCHS=arm64 \
           ONLY_ACTIVE_ARCH=NO \
           BUILD_DIR=build \
           clean build

# Build for simulator (x86_64)
echo "Building for x86_64 (simulator)..."
xcodebuild -project BiometricExtension.xcodeproj \
           -scheme BiometricExtension \
           -configuration Release \
           -sdk iphonesimulator \
           ARCHS=x86_64 \
           ONLY_ACTIVE_ARCH=NO \
           BUILD_DIR=build \
           clean build

# Create universal library
echo "Creating universal library..."
lipo -create \
  build/Release-iphoneos/libBiometricExtension.a \
  build/Release-iphonesimulator/libBiometricExtension.a \
  -output BiometricExtension.a

echo "Build complete! Library created: BiometricExtension.a"

