package com.fluocode.ane.biometric;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Color;
import android.os.Build;
import android.os.Bundle;
import android.view.View;
import android.view.Window;
import android.view.WindowInsetsController;

import androidx.annotation.NonNull;
import androidx.annotation.Nullable;
import androidx.annotation.RequiresApi;
import androidx.biometric.BiometricPrompt;
import androidx.core.content.ContextCompat;
import androidx.core.view.WindowCompat;
import androidx.fragment.app.FragmentActivity;

import com.adobe.fre.FREContext;

import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Executor;

@RequiresApi(api = Build.VERSION_CODES.P)
public class BiometricPromptActivity extends FragmentActivity {

	private static final String EXTRA_REASON = "com.fluocode.ane.biometric.EXTRA_REASON";
	private static final String EXTRA_CANCEL = "com.fluocode.ane.biometric.EXTRA_CANCEL";
	private static final String EXTRA_SESSION_ID = "com.fluocode.ane.biometric.EXTRA_SESSION_ID";

	private static final Map<String, Session> sessions = new ConcurrentHashMap<String, Session>();

	private String sessionId;

	private static class Session {
		final FREContext context;

		Session(FREContext context) {
			this.context = context;
		}
	}

	public static void startAuthentication(Activity hostActivity, FREContext freContext, String reason, String cancelText) {
		if (hostActivity == null || freContext == null) {
			return;
		}

		String id = UUID.randomUUID().toString();
		sessions.put(id, new Session(freContext));

		Intent intent = new Intent(hostActivity, BiometricPromptActivity.class);
		intent.putExtra(EXTRA_REASON, reason);
		intent.putExtra(EXTRA_CANCEL, cancelText);
		intent.putExtra(EXTRA_SESSION_ID, id);
		intent.addFlags(Intent.FLAG_ACTIVITY_NO_ANIMATION);
		hostActivity.startActivity(intent);
		hostActivity.overridePendingTransition(0, 0);
	}

	@Override
	protected void onCreate(@Nullable Bundle savedInstanceState) {
		super.onCreate(savedInstanceState);
		overridePendingTransition(0, 0);

		// Configure the navigation bar immediately after onCreate.
		// Try configuring it directly first.
		configureNavigationBar();
		
		// Also schedule an additional configuration after the window is fully ready.
		if (getWindow() != null) {
			View decorView = getWindow().getDecorView();
			if (decorView != null) {
				decorView.post(new Runnable() {
					@Override
					public void run() {
						configureNavigationBar();
					}
				});
			}
		}

		if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) {
			finishWithError("AUTHENTICATION_ERROR", "BiometricPrompt requires Android 9 (API 28) or higher");
			return;
		}

		Intent intent = getIntent();
		if (intent == null) {
			finishWithError("AUTHENTICATION_ERROR", "Missing authentication intent");
			return;
		}

		sessionId = intent.getStringExtra(EXTRA_SESSION_ID);
		Session session = sessions.get(sessionId);

		if (session == null) {
			finish();
			return;
		}

		String reason = intent.getStringExtra(EXTRA_REASON);
		String cancelText = intent.getStringExtra(EXTRA_CANCEL);

		Executor executor = ContextCompat.getMainExecutor(this);
		BiometricPrompt biometricPrompt = new BiometricPrompt(this, executor, new BiometricPrompt.AuthenticationCallback() {
			@Override
			public void onAuthenticationSucceeded(@NonNull BiometricPrompt.AuthenticationResult result) {
				super.onAuthenticationSucceeded(result);
				dispatchStatus(session, "AUTHENTICATION_SUCCESS", "Authentication successful");
				finish();
			}

			@Override
			public void onAuthenticationError(int errorCode, @NonNull CharSequence errString) {
				super.onAuthenticationError(errorCode, errString);
				if (errorCode == BiometricPrompt.ERROR_USER_CANCELED || errorCode == BiometricPrompt.ERROR_NEGATIVE_BUTTON) {
					dispatchStatus(session, "AUTHENTICATION_FAILED", "User canceled");
				} else {
					dispatchStatus(session, "AUTHENTICATION_ERROR", errString.toString());
				}
				finish();
			}

			@Override
			public void onAuthenticationFailed() {
				super.onAuthenticationFailed();
				dispatchStatus(session, "AUTHENTICATION_FAILED", "Authentication failed");
			}
		});

		BiometricPrompt.PromptInfo promptInfo = new BiometricPrompt.PromptInfo.Builder()
			.setTitle("Biometric Authentication")
			.setSubtitle(reason)
			.setNegativeButtonText(cancelText)
			.build();

		biometricPrompt.authenticate(promptInfo);
	}

	@Override
	public void onWindowFocusChanged(boolean hasFocus) {
		super.onWindowFocusChanged(hasFocus);
		if (hasFocus) {
			// Configure the navigation bar when the window has focus.
			configureNavigationBar();
		}
	}

	@Override
	protected void onResume() {
		super.onResume();
		// Configure the navigation bar to be transparent after the window is ready.
		configureNavigationBar();
	}

	@Override
	protected void onStop() {
		super.onStop();
		overridePendingTransition(0, 0);
	}

	@Override
	protected void onDestroy() {
		super.onDestroy();
		if (sessionId != null) {
			sessions.remove(sessionId);
			sessionId = null;
		}
	}

	private void finishWithError(String code, String message) {
		Session session = sessionId != null ? sessions.get(sessionId) : null;
		if (session != null) {
			dispatchStatus(session, code, message);
		}
		finish();
		overridePendingTransition(0, 0);
	}

	private void dispatchStatus(Session session, String code, String message) {
		try {
			if (session != null && session.context != null) {
				session.context.dispatchStatusEventAsync(code, message);
			}
		} catch (Exception ignored) {
			// ignore dispatch errors
		}
	}

	/**
	 * Configure the system navigation bar to be transparent.
	 * This removes the white bar that may appear at the bottom when the biometric dialog is shown.
	 */
	private void configureNavigationBar() {
		Window window = getWindow();
		if (window == null) {
			return;
		}

		// Make the navigation bar and status bar transparent (API 21+).
		// This should be done first before any other configuration.
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
			window.setNavigationBarColor(Color.TRANSPARENT);
			window.setStatusBarColor(Color.TRANSPARENT);
		}

		// Safely obtain the decorView.
		View decorView = window.getDecorView();
		if (decorView == null) {
			return;
		}

		// Enable edge-to-edge so content extends beneath the navigation bar.
		try {
			WindowCompat.setDecorFitsSystemWindows(window, false);
		} catch (Exception e) {
			// If WindowCompat is not available, continue with manual flags.
		}

		// Get current system UI flags.
		int flags = decorView.getSystemUiVisibility();
		
		// Configure flags so the content extends beneath the navigation bar.
		flags |= View.SYSTEM_UI_FLAG_LAYOUT_STABLE;
		flags |= View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION;
		flags |= View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN;

		// Configure based on the Android version.
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
			// For Android 11+ (API 30+), use WindowInsetsController.
			try {
				WindowInsetsController controller = window.getInsetsController();
				if (controller != null) {
					// Ensure there is no light appearance in the navigation bars.
					controller.setSystemBarsAppearance(0, WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS);
					// Force the navigation bar to be transparent.
					controller.setSystemBarsAppearance(0, WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS);
				}
			} catch (Exception e) {
				// If it fails, fall back to manual flags.
			}
		} else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
			// For Android 8.0-10, do not use LIGHT_NAVIGATION_BAR to avoid a light navigation bar.
			// Use only layout flags.
		} else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
			// For Android 6.0-7.1, use only layout flags.
		}

		// Apply all flags.
		decorView.setSystemUiVisibility(flags);
		
		// Force another update of the system bar colors again.
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
			window.setNavigationBarColor(Color.TRANSPARENT);
			window.setStatusBarColor(Color.TRANSPARENT);
		}
	}
}


