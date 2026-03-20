# 📘 ANE Biometric Extension

Air Native Extension (ANE) that enables Adobe AIR apps to authenticate users using device biometrics (fingerprint/face) on **Android** and **iOS**.

## 🛠️ Setup (for your AIR app)

Add the extension ID to your `app.xml`:

```xml
<extensions>
  <extensionID>com.fluocode.ane.biometric</extensionID>
</extensions>
```

## 🧩 End-User API (ActionScript 3)

The ANE exposes:
- `com.fluocode.ane.biometric.BiometricExtension` (singleton)

Results are delivered as `flash.events.StatusEvent.STATUS` events.

### 🧰 Function Snippets (all public methods)

#### `getInstance() : BiometricExtension`

```actionscript
import com.fluocode.ane.biometric.BiometricExtension;

var biometric:BiometricExtension = BiometricExtension.getInstance();
```

#### `isAvailable() : Boolean`

```actionscript
if (biometric.isAvailable()) {
    trace("Biometric authentication is available");
} else {
    trace("Biometrics are not available on this device");
}
```

#### `getBiometricType() : String`

```actionscript
var type:String = biometric.getBiometricType();
// Common values: "fingerprint", "face", "biometric", "none" (or null if not retrievable)
trace("Biometric type: " + type);
```

#### `authenticate(reasonMessage:String, cancelMessage:String) : void`

```actionscript
import flash.events.StatusEvent;

biometric.addEventListener(StatusEvent.STATUS, onBiometricStatus);
biometric.authenticate("Please authenticate to log in", "Cancel");
```

#### `dispose() : void`

```actionscript
// Call when your screen/app no longer needs biometric authentication.
biometric.dispose();
```

### 📣 Authentication Events (`StatusEvent.STATUS`)

Handle outcomes by switching on `event.code`. `StatusEvent.level` may contain a reason/error message provided by the native layer.

```actionscript
import com.fluocode.ane.biometric.BiometricExtension;
import flash.events.StatusEvent;

private function onBiometricStatus(event:StatusEvent):void
    {
        switch(event.code)
        {
            case BiometricExtension.AUTHENTICATION_SUCCESS:
                statusTextField.appendText("\n✓ Authentication successful!\n");
                statusTextField.appendText("You can now proceed with login.\n");
                break;
            case BiometricExtension.AUTHENTICATION_FAILED:
                statusTextField.appendText("\n✗ Authentication failed\n");
                statusTextField.appendText("Reason: " + event.level + "\n");
                statusTextField.appendText("Please try again.\n");
                break;
            case BiometricExtension.AUTHENTICATION_ERROR:
                statusTextField.appendText("\n✗ Authentication error\n");
                statusTextField.appendText("Error: " + event.level + "\n");
                break;
            case BiometricExtension.BIOMETRIC_NOT_AVAILABLE:
                statusTextField.appendText("\n✗ Biometric not available\n");
                statusTextField.appendText("Reason: " + event.level + "\n");
                break;
            case BiometricExtension.BIOMETRIC_NOT_ENROLLED:
                statusTextField.appendText("\n✗ No biometric enrolled\n");
                statusTextField.appendText("Please enroll a fingerprint or face in device settings.\n");
                break;
            default:
                statusTextField.appendText("\nUnknown event: " + event.code + "\n");
                break;
        }
    }
```

## 🚀 Example Walkthrough (Quick Start)

Minimal wiring based on `examples/BiometricExample.as`:

```actionscript
// Create singleton and register the status listener
biometricExtension = BiometricExtension.getInstance();
biometricExtension.addEventListener(StatusEvent.STATUS, onBiometricStatus);

// Check availability first
checkBiometricAvailability();

private function checkBiometricAvailability():void {
    statusTextField.appendText("Checking biometric availability...\n");

    if (biometricExtension.isAvailable()) {
        var type:String = biometricExtension.getBiometricType();
        statusTextField.appendText("✓ Biometric authentication is available\n");
        statusTextField.appendText("Type: " + type + "\n");
        statusTextField.appendText("\nClick 'Authenticate' to start biometric authentication.\n");
    } else {
        statusTextField.appendText("✗ Biometric authentication is not available\n");
        statusTextField.appendText("Please ensure:\n");
        statusTextField.appendText("- Device has biometric hardware\n");
        statusTextField.appendText("- Biometric is enrolled on the device\n");
        statusTextField.appendText("- App has proper permissions\n");
    }
}
```

## 🧾 Native Manifest Additions (bundled via `extension.xml`)

This ANE bundles the required Android `manifestAdditions` and the iOS `InfoAdditions`/`Entitlements` through `extension.xml`.

### 🤖 Android `manifestAdditions`

```xml
<manifest android:installLocation="auto">
  <uses-permission android:name="android.permission.USE_BIOMETRIC" />
  <uses-permission android:name="android.permission.USE_FINGERPRINT" />
  <uses-feature android:name="android.hardware.fingerprint" android:required="false" />
  <uses-feature android:name="android.hardware.biometrics.face" android:required="false" />

  <application>
    <activity
      android:name="com.fluocode.ane.biometric.BiometricPromptActivity"
      android:exported="false"
      android:theme="@android:style/Theme.Translucent.NoTitleBar" />
  </application>
</manifest>
```

### 🍎 iOS `InfoAdditions` and `Entitlements`

```xml
<iPhone>
  <InfoAdditions><![CDATA[
    <key>NSFaceIDUsageDescription</key>
    <string>This app uses Face ID to authenticate users</string>
  ]]></InfoAdditions>

  <Entitlements><![CDATA[
    <key>com.apple.developer.local-authentication</key>
    <true/>
  ]]></Entitlements>
</iPhone>
```


## 📘 ANE Biometric Extension

Air Native Extension (ANE) that enables Adobe AIR apps to authenticate users using device biometrics (fingerprint/face) on **Android** and **iOS**.



```

## Requirements

### Android
- Minimum SDK: Android 6.0 (API 23)
- Target SDK: Android 13 (API 33)
- AndroidX libraries required

### iOS
- Minimum iOS: iOS 9.0
- Face ID support requires iOS 11.0+
- Touch ID support requires iOS 8.0+

### Adobe AIR
- AIR SDK 45.0 or higher

## Project Structure

```
ANE-Biometric/
├── actionscript/              # ActionScript 3 bridge code
│   └── com/ane/biometric/
│       ├── BiometricExtension.as
│       └── BiometricEvent.as
├── android/                   # Android native code
│   ├── src/com/ane/biometric/
│   │   ├── BiometricExtension.java
│   │   ├── BiometricExtensionContext.java
│   │   └── BiometricExtensionInitializer.java
│   ├── libs/
│   │   └── FlashRuntimeExtensions.jar
│   ├── build.gradle
│   ├── AndroidManifest.xml
│   └── proguard-rules.pro
├── ios/                       # iOS native code
│   ├── BiometricExtension.m
│   ├── BiometricExtension.h
│   └── FlashRuntimeExtensions.h
└── extension.xml              # ANE extension descriptor
```


```

### API Reference

#### Methods

- `isAvailable():Boolean` - Check if biometric authentication is available
- `getBiometricType():String` - Get the type of biometric (fingerprint, face, or biometric)
- `authenticate(reasonMessage:String, cancelMessage:String):void` - Start biometric authentication
- `dispose():void` - Dispose the extension context

#### Events

- `AUTHENTICATION_SUCCESS` - Authentication was successful
- `AUTHENTICATION_FAILED` - Authentication failed (user canceled, wrong biometric, etc.)
- `AUTHENTICATION_ERROR` - An error occurred during authentication
- `BIOMETRIC_NOT_AVAILABLE` - Biometric authentication is not available on the device
- `BIOMETRIC_NOT_ENROLLED` - No biometric is enrolled on the device

## Integration in Your AIR App

1. Add the ANE to your AIR project:
   - In Flash Builder: Project Properties → Native Extensions → Add ANE
   - In Animate CC: Publish Settings → AIR Settings → Native Extensions

2. Update your `app.xml` to include the extension:
```xml
<extensions>
    <extensionID>com.fluocode.ane.biometric</extensionID>
</extensions>
```

3. For iOS, ensure `NSFaceIDUsageDescription` is in your Info.plist (handled by extension.xml)

## Troubleshooting

### Android Issues

- **ClassNotFoundException**: Ensure `FlashRuntimeExtensions.jar` is in the `android/libs` directory
- **Biometric not working**: Check that minimum SDK is 23 (Android 6.0) or higher
- **Build errors**: Ensure AndroidX libraries are properly configured

### iOS Issues

- **Linker errors**: Ensure `LocalAuthentication.framework` is linked
- **Face ID not working**: Check that Info.plist includes `NSFaceIDUsageDescription`
- **Architecture mismatch**: Ensure you're using a universal library with all required architectures

## License

This project is provided as-is for educational and development purposes.

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## Support

For issues and questions, please open an issue on the project repository.

## 🔐 API Keys / Credentials

This ANE does not require any external API keys or credentials.

Biometric authentication is handled by the device operating system (AndroidX Biometric on Android and `LocalAuthentication` on iOS). Your app only needs to:

1. Include the ANE in `app.xml` using the `extensionID` `com.fluocode.ane.biometric`.
2. Ensure biometrics are enabled and enrolled on the user device.

The required Android permissions and iOS Face ID usage string are bundled by `extension.xml`.
-->
***
If You like what I make please donate:
[![Foo](https://www.paypalobjects.com/en_GB/i/btn/btn_donate_SM.gif)](https://www.paypal.com/cgi-bin/webscr?cmd=_s-xclick&hosted_button_id=4QBWVDKEVRL46)
*** 	
