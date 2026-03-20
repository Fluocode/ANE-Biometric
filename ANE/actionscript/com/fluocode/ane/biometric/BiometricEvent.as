package com.fluocode.ane.biometric
{
	import flash.events.Event;
	
	/**
	 * Optional event type for biometric outcomes.
	 *
	 * Note: `BiometricExtension` currently dispatches `flash.events.StatusEvent`
	 * (`StatusEvent.STATUS`) directly, so this event class is not used by the
	 * bridge implementation. You can still use `BiometricEvent` in your own
	 * code if you choose to wrap/translate native outcomes into a strongly
	 * typed event.
	 */
	public class BiometricEvent extends Event
	{
		/**
		 * Event code dispatched when biometric authentication succeeds.
		 */
		public static const AUTHENTICATION_SUCCESS:String = "AUTHENTICATION_SUCCESS";
		
		/**
		 * Event code dispatched when biometric authentication fails.
		 */
		public static const AUTHENTICATION_FAILED:String = "AUTHENTICATION_FAILED";
		
		/**
		 * Event code dispatched when an unrecoverable native error occurs.
		 */
		public static const AUTHENTICATION_ERROR:String = "AUTHENTICATION_ERROR";
		
		/**
		 * Event code dispatched when biometrics are not available on the device.
		 */
		public static const BIOMETRIC_NOT_AVAILABLE:String = "BIOMETRIC_NOT_AVAILABLE";
		
		/**
		 * Event code dispatched when no biometric is enrolled on the device.
		 */
		public static const BIOMETRIC_NOT_ENROLLED:String = "BIOMETRIC_NOT_ENROLLED";
		
		/**
		 * Human-readable message associated with the event.
		 * The native layer may provide details such as failure reasons or errors.
		 */
		public var message:String;
		
		/**
		 * Creates a new `BiometricEvent`.
		 *
		 * @param type One of the event code constants defined on this class
		 *             (for example, `AUTHENTICATION_SUCCESS`).
		 * @param message Human-readable details associated with the outcome.
		 * @param bubbles Whether the event bubbles.
		 * @param cancelable Whether the event can be canceled.
		 */
		public function BiometricEvent(type:String, message:String = "", bubbles:Boolean = false, cancelable:Boolean = false)
		{
			super(type, bubbles, cancelable);
			this.message = message;
		}
		
		/**
		 * Creates a copy of the event instance.
		 *
		 * @return A cloned instance of this event.
		 */
		override public function clone():Event
		{
			return new BiometricEvent(type, message, bubbles, cancelable);
		}
	}
}

