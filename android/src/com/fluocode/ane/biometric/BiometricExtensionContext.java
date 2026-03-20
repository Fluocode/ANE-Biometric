package com.fluocode.ane.biometric;

import android.util.Log;
import com.adobe.fre.FREContext;
import com.adobe.fre.FREFunction;

import java.util.HashMap;
import java.util.Map;

/**
 * Extension context for Biometric ANE
 */
public class BiometricExtensionContext extends FREContext {
	
	private static final String TAG = "BiometricExtension";
	
	@Override
	public Map<String, FREFunction> getFunctions() {
		Map<String, FREFunction> functions = new HashMap<String, FREFunction>();
		
		functions.put("isAvailable", new BiometricExtension.IsAvailableFunction());
		functions.put("getBiometricType", new BiometricExtension.GetBiometricTypeFunction());
		functions.put("authenticate", new BiometricExtension.AuthenticateFunction());
		
		return functions;
	}
	
	@Override
	public void dispose() {
		Log.d(TAG, "BiometricExtensionContext disposed");
	}
}

