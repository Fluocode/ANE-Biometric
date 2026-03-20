#!/bin/bash
# Build script for creating the ANE package
# This script builds both Android and iOS libraries and packages them into an ANE

echo "Building BiometricExtension ANE..."

# Build Android library
echo "Building Android library..."
cd android
./gradlew clean assembleRelease createJar
cd ..

# Check if Android JAR was created
if [ ! -f "android/build/libs/BiometricExtension.jar" ]; then
    echo "Error: Android JAR not found!"
    exit 1
fi

# Build iOS library (if Xcode project exists)
if [ -f "ios/BiometricExtension.xcodeproj/project.pbxproj" ]; then
    echo "Building iOS library..."
    cd ios
    bash build_ios.sh
    cd ..
fi

# Check if iOS library exists
if [ ! -f "ios/BiometricExtension.a" ]; then
    echo "Warning: iOS library not found. ANE will be Android-only."
fi

# Package ANE (requires Adobe AIR SDK and adt tool)
echo "Packaging ANE..."
if [ -z "$AIR_SDK_PATH" ]; then
    echo "Warning: AIR_SDK_PATH not set. Please set it to your AIR SDK path."
    echo "Example: export AIR_SDK_PATH=/path/to/AIRSDK"
    exit 1
fi

# Create platforms directory structure
mkdir -p platforms/Android-ARM
mkdir -p platforms/Android-x86
mkdir -p platforms/iPhone-ARM
mkdir -p platforms/iPhone-ARM64
mkdir -p platforms/iPhone-x86
mkdir -p platforms/iPhone-x86_64

# Copy Android library
cp android/build/libs/BiometricExtension.jar platforms/Android-ARM/
cp android/build/libs/BiometricExtension.jar platforms/Android-x86/

# Copy iOS library (if exists)
if [ -f "ios/BiometricExtension.a" ]; then
    cp ios/BiometricExtension.a platforms/iPhone-ARM/
    cp ios/BiometricExtension.a platforms/iPhone-ARM64/
    cp ios/BiometricExtension.a platforms/iPhone-x86/
    cp ios/BiometricExtension.a platforms/iPhone-x86_64/
fi

# Package ANE using adt
$AIR_SDK_PATH/bin/adt -package -target ane BiometricExtension.ane extension.xml \
  -platform Android-ARM -C platforms/Android-ARM BiometricExtension.jar \
  -platform Android-x86 -C platforms/Android-x86 BiometricExtension.jar \
  -platform iPhone-ARM -C platforms/iPhone-ARM BiometricExtension.a \
  -platform iPhone-ARM64 -C platforms/iPhone-ARM64 BiometricExtension.a \
  -platform iPhone-x86 -C platforms/iPhone-x86 BiometricExtension.a \
  -platform iPhone-x86_64 -C platforms/iPhone-x86_64 BiometricExtension.a

echo "ANE build complete! Output: BiometricExtension.ane"

