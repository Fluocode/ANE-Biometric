package com.fluocode.ane.biometric;

import android.content.Context;
import android.util.Log;
import com.adobe.fre.FREContext;
import com.adobe.fre.FREExtension;

/**
 * Extension initializer for Biometric ANE
 */
public class BiometricExtensionInitializer implements FREExtension {
	
	private static final String TAG = "BiometricExtension";
	
	@Override
	public FREContext createContext(String type) {
		Log.d(TAG, "Creating BiometricExtensionContext");
		return new BiometricExtensionContext();
	}
	
	@Override
	public void dispose() {
		Log.d(TAG, "BiometricExtensionInitializer disposed");
	}
	
	@Override
	public void initialize() {
		Log.d(TAG, "BiometricExtensionInitializer initialized");
	}
}

