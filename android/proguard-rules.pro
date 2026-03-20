# Add project specific ProGuard rules here.
# Keep Flash Runtime Extensions classes
-keep class com.adobe.fre.** { *; }
-keep class com.fluocode.ane.biometric.** { *; }

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

