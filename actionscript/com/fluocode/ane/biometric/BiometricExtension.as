package com.fluocode.ane.biometric
{
	import flash.events.EventDispatcher;
	import flash.events.StatusEvent;
	import flash.external.ExtensionContext;
	
	/**
	 * Air Native Extension (ANE) bridge for biometric authentication.
	 *
	 * This class exposes a small ActionScript API backed by native Android/iOS
	 * code, and reports outcomes through `flash.events.StatusEvent.STATUS`.
	 *
	 * @version 1.0.0
	 */
	public class BiometricExtension extends EventDispatcher
	{
		private static var _instance:BiometricExtension;
		private var _extContext:ExtensionContext;
		
		/**
		 * Event code dispatched when biometric authentication succeeds.
		 * When received, listen to `StatusEvent.STATUS`.
		 */
		public static const AUTHENTICATION_SUCCESS:String = "AUTHENTICATION_SUCCESS";
		
		/**
		 * Event code dispatched when biometric authentication fails.
		 * The native layer may use `StatusEvent.level` to provide a reason
		 * (for example, user cancellation).
		 */
		public static const AUTHENTICATION_FAILED:String = "AUTHENTICATION_FAILED";
		
		/**
		 * Event code dispatched when an unrecoverable native error occurs.
		 * The native layer may use `StatusEvent.level` to provide an error
		 * message.
		 */
		public static const AUTHENTICATION_ERROR:String = "AUTHENTICATION_ERROR";
		
		/**
		 * Event code dispatched when biometrics are not available on the device.
		 * The native layer may use `StatusEvent.level` to provide details.
		 */
		public static const BIOMETRIC_NOT_AVAILABLE:String = "BIOMETRIC_NOT_AVAILABLE";
		
		/**
		 * Event code dispatched when no biometric is enrolled on the device.
		 * The native layer may use `StatusEvent.level` to provide details.
		 */
		public static const BIOMETRIC_NOT_ENROLLED:String = "BIOMETRIC_NOT_ENROLLED";
		
		/**
		 * ANE extension ID used to create the underlying `ExtensionContext`.
		 */
		private static const EXTENSION_ID:String = "com.fluocode.ane.biometric";
		private static const FUNCTION_IS_AVAILABLE:String = "isAvailable";
		private static const FUNCTION_AUTHENTICATE:String = "authenticate";
		private static const FUNCTION_GET_BIOMETRIC_TYPE:String = "getBiometricType";
		
		/**
		 * Creates an extension instance and initializes the underlying
		 * `ExtensionContext`.
		 *
		 * Typically you should obtain the singleton instance using
		 * `BiometricExtension.getInstance()`.
		 */
		public function BiometricExtension()
		{
			_extContext = ExtensionContext.createExtensionContext(EXTENSION_ID, null);
			
			if (_extContext)
			{
				_extContext.addEventListener(StatusEvent.STATUS, onStatus);
			}
			else
			{
				trace("BiometricExtension: Failed to create extension context");
			}
		}
		
		/**
		 * Returns the singleton instance.
		 *
		 * @return The shared `BiometricExtension` instance.
		 */
		public static function getInstance():BiometricExtension
		{
			if (!_instance)
			{
				_instance = new BiometricExtension();
			}
			return _instance;
		}
		
		/**
		 * Checks whether biometric authentication is available on the current device.
		 *
		 * @return `true` if biometric authentication is available; `false` otherwise.
		 */
		public function isAvailable():Boolean
		{
			if (!_extContext) return false;
			
			try
			{
				var result:Object = _extContext.call(FUNCTION_IS_AVAILABLE);
				return result as Boolean;
			}
			catch (e:Error)
			{
				trace("BiometricExtension.isAvailable error: " + e.message);
				return false;
			}
		}
		
		/**
		 * Returns a human-readable description of the biometric type supported
		 * by the device (for example: `fingerprint`, `face`, or a generic value).
		 *
		 * @return The biometric type as a `String`, or `null` if it cannot be determined.
		 */
		public function getBiometricType():String
		{
			if (!_extContext) return null;
			
			try
			{
				var result:Object = _extContext.call(FUNCTION_GET_BIOMETRIC_TYPE);
				return result as String;
			}
			catch (e:Error)
			{
				trace("BiometricExtension.getBiometricType error: " + e.message);
				return null;
			}
		}
		
		/**
		 * Starts biometric authentication (fingerprint and/or face depending on device support).
		 *
		 * Native code will report the outcome asynchronously by dispatching
		 * `flash.events.StatusEvent.STATUS` events. The event outcome is determined by
		 * `event.code`, using the constants defined on this class.
		 *
		 * Commonly expected `event.code` values include:
		 * `AUTHENTICATION_SUCCESS`, `AUTHENTICATION_FAILED`, `AUTHENTICATION_ERROR`,
		 * `BIOMETRIC_NOT_AVAILABLE`, and `BIOMETRIC_NOT_ENROLLED`.
		 * The native layer may provide details in `StatusEvent.level`.
		 *
		 * @param reasonMessage The message shown to the user during authentication.
		 * @param cancelMessage Optional cancel button text (used by some platforms).
		 */
		public function authenticate(reasonMessage:String = "Please authenticate to continue", cancelMessage:String = "Cancel"):void
		{
			if (!_extContext)
			{
				dispatchEvent(new StatusEvent(StatusEvent.STATUS, false, false, AUTHENTICATION_ERROR, "Extension context not available"));
				return;
			}
			
			try
			{
				_extContext.call(FUNCTION_AUTHENTICATE, reasonMessage, cancelMessage);
			}
			catch (e:Error)
			{
				trace("BiometricExtension.authenticate error: " + e.message);
				dispatchEvent(new StatusEvent(StatusEvent.STATUS, false, false, AUTHENTICATION_ERROR, e.message));
			}
		}
		
		/**
		 * Forwards native `StatusEvent.STATUS` events to any listeners attached to this
		 * dispatcher.
		 *
		 * @param event The `StatusEvent` received from the native extension context.
		 */
		private function onStatus(event:StatusEvent):void
		{
			dispatchEvent(event);
		}
		
		/**
		 * Releases resources associated with the native `ExtensionContext`.
		 * After disposal, this instance may no longer be able to make native calls.
		 */
		public function dispose():void
		{
			if (_extContext)
			{
				_extContext.removeEventListener(StatusEvent.STATUS, onStatus);
				_extContext.dispose();
				_extContext = null;
			}
		}
	}
}

