@echo off
REM Build script for creating the ANE package (Windows)
REM This script builds both Android and iOS libraries and packages them into an ANE

echo Building BiometricExtension ANE...

REM Build Android library
echo Building Android library...
cd android
call gradlew.bat clean assembleRelease createJar
cd ..

REM Check if Android JAR was created
if not exist "android\build\libs\BiometricExtension.jar" (
    echo Error: Android JAR not found!
    exit /b 1
)

REM Package ANE (requires Adobe AIR SDK and adt tool)
echo Packaging ANE...
if "%AIR_SDK_PATH%"=="" (
    echo Warning: AIR_SDK_PATH not set. Please set it to your AIR SDK path.
    echo Example: set AIR_SDK_PATH=C:\path\to\AIRSDK
    exit /b 1
)

REM Create platforms directory structure
if not exist "platforms" mkdir platforms
if not exist "platforms\Android-ARM" mkdir platforms\Android-ARM
if not exist "platforms\Android-x86" mkdir platforms\Android-x86
if not exist "platforms\iPhone-ARM" mkdir platforms\iPhone-ARM
if not exist "platforms\iPhone-ARM64" mkdir platforms\iPhone-ARM64
if not exist "platforms\iPhone-x86" mkdir platforms\iPhone-x86
if not exist "platforms\iPhone-x86_64" mkdir platforms\iPhone-x86_64

REM Copy Android library
copy "android\build\libs\BiometricExtension.jar" "platforms\Android-ARM\"
copy "android\build\libs\BiometricExtension.jar" "platforms\Android-x86\"

REM Copy iOS library (if exists)
if exist "ios\BiometricExtension.a" (
    copy "ios\BiometricExtension.a" "platforms\iPhone-ARM\"
    copy "ios\BiometricExtension.a" "platforms\iPhone-ARM64\"
    copy "ios\BiometricExtension.a" "platforms\iPhone-x86\"
    copy "ios\BiometricExtension.a" "platforms\iPhone-x86_64\"
)

REM Package ANE using adt
"%AIR_SDK_PATH%\bin\adt.bat" -package -target ane BiometricExtension.ane extension.xml ^
  -platform Android-ARM -C platforms\Android-ARM BiometricExtension.jar ^
  -platform Android-x86 -C platforms\Android-x86 BiometricExtension.jar ^
  -platform iPhone-ARM -C platforms\iPhone-ARM BiometricExtension.a ^
  -platform iPhone-ARM64 -C platforms\iPhone-ARM64 BiometricExtension.a ^
  -platform iPhone-x86 -C platforms\iPhone-x86 BiometricExtension.a ^
  -platform iPhone-x86_64 -C platforms\iPhone-x86_64 BiometricExtension.a

echo ANE build complete! Output: BiometricExtension.ane

