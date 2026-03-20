package com.fluocode.ane.biometric;

import android.app.Activity;
import android.content.Context;
import android.content.pm.PackageManager;
import android.os.Build;
import androidx.annotation.RequiresApi;
import androidx.biometric.BiometricManager;

import com.adobe.fre.FREContext;
import com.adobe.fre.FREFunction;
import com.adobe.fre.FREObject;

/**
 * Main extension class for Android biometric authentication
 */
public class BiometricExtension implements FREFunction {
	
	@Override
	public FREObject call(FREContext context, FREObject[] args) {
		return null;
	}
	
	public static class IsAvailableFunction implements FREFunction {
		@Override
		public FREObject call(FREContext ctx, FREObject[] args) {
			try {
				Context appContext = ctx.getActivity().getApplicationContext();
				
				if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
					BiometricManager biometricManager = BiometricManager.from(appContext);
					
					int canAuthenticate = biometricManager.canAuthenticate(
						BiometricManager.Authenticators.BIOMETRIC_STRONG | 
						BiometricManager.Authenticators.BIOMETRIC_WEAK
					);
					
					boolean available = (canAuthenticate == BiometricManager.BIOMETRIC_SUCCESS);
					return FREObject.newObject(available);
				} else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
					// Fallback for older Android versions using FingerprintManager
					PackageManager pm = appContext.getPackageManager();
					boolean hasFingerprint = pm.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT);
					return FREObject.newObject(hasFingerprint);
				}
				
				return FREObject.newObject(false);
			} catch (Exception e) {
				e.printStackTrace();
				try {
					return FREObject.newObject(false);
				} catch (Exception ex) {
					return null;
				}
			}
		}
	}
	
	public static class GetBiometricTypeFunction implements FREFunction {
		@Override
		public FREObject call(FREContext ctx, FREObject[] args) {
			try {
				Context appContext = ctx.getActivity().getApplicationContext();
				String type = "none";
				
				if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
					BiometricManager biometricManager = BiometricManager.from(appContext);
					
					int canAuthenticate = biometricManager.canAuthenticate(
						BiometricManager.Authenticators.BIOMETRIC_STRONG | 
						BiometricManager.Authenticators.BIOMETRIC_WEAK
					);
					
					if (canAuthenticate == BiometricManager.BIOMETRIC_SUCCESS) {
						PackageManager pm = appContext.getPackageManager();
						boolean hasFingerprint = pm.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT);
						boolean hasFace = pm.hasSystemFeature(PackageManager.FEATURE_FACE);
						
						if (hasFingerprint) {
							type = "fingerprint";
						} else if (hasFace) {
							type = "face";
						} else {
							type = "biometric";
						}
					}
				} else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
					PackageManager pm = appContext.getPackageManager();
					if (pm.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT)) {
						type = "fingerprint";
					}
				}
				
				return FREObject.newObject(type);
			} catch (Exception e) {
				e.printStackTrace();
				try {
					return FREObject.newObject("unknown");
				} catch (Exception ex) {
					return null;
				}
			}
		}
	}
	
	public static class AuthenticateFunction implements FREFunction {
		@Override
		public FREObject call(FREContext ctx, FREObject[] args) {
			try {
				String reason = args[0].getAsString();
				String cancelText = args.length > 1 ? args[1].getAsString() : "Cancel";
				
				Activity activity = ctx.getActivity();
				if (activity == null) {
					ctx.dispatchStatusEventAsync("AUTHENTICATION_ERROR", "Activity is null");
					return null;
				}
				
				if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
					BiometricPromptActivity.startAuthentication(activity, ctx, reason, cancelText);
				} else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
					authenticateWithFingerprintManager(activity, ctx, reason);
				} else {
					ctx.dispatchStatusEventAsync("BIOMETRIC_NOT_AVAILABLE", "Biometric authentication requires Android 6.0 or higher");
				}
				
				return null;
			} catch (Exception e) {
				e.printStackTrace();
				try {
					ctx.dispatchStatusEventAsync("AUTHENTICATION_ERROR", e.getMessage());
				} catch (Exception ex) {
					// Ignore
				}
				return null;
			}
		}
		
		@RequiresApi(api = Build.VERSION_CODES.M)
		private void authenticateWithFingerprintManager(Activity activity, FREContext ctx, String reason) {
			// Fallback implementation for Android M-P using FingerprintManager
			// This is a simplified version - full implementation would require more setup
			ctx.dispatchStatusEventAsync("AUTHENTICATION_ERROR", "FingerprintManager not fully implemented. Use Android P+ for full support.");
		}
	}
}

