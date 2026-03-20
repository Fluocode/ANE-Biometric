package examples
{
	import com.fluocode.ane.biometric.BiometricExtension;
	import flash.display.Sprite;
	import flash.events.MouseEvent;
	import flash.events.StatusEvent;
	import flash.text.TextField;
	import flash.text.TextFormat;
	
	/**
	 * Example usage of the `BiometricExtension` ANE.
	 *
	 * This sample demonstrates:
	 * - Creating the singleton instance (`BiometricExtension.getInstance()`).
	 * - Checking availability via `isAvailable()`.
	 * - Listening for `StatusEvent.STATUS` and reading `event.code` and `event.level`.
	 */
	public class BiometricExample extends Sprite
	{
		private var biometricExtension:BiometricExtension;
		private var statusTextField:TextField;
		private var authenticateButton:Sprite;
		
		/**
		 * Creates the demo UI and starts the availability check.
		 */
		public function BiometricExample()
		{
			// Initialize UI
			setupUI();
			
			// Initialize biometric extension
			biometricExtension = BiometricExtension.getInstance();
			
			// Add event listener
			biometricExtension.addEventListener(StatusEvent.STATUS, onBiometricStatus);
			
			// Check if biometric is available
			checkBiometricAvailability();
		}
		
		private function setupUI():void
		{
			// Create status text field
			statusTextField = new TextField();
			statusTextField.width = 400;
			statusTextField.height = 300;
			statusTextField.x = 50;
			statusTextField.y = 50;
			statusTextField.border = true;
			statusTextField.multiline = true;
			statusTextField.wordWrap = true;
			statusTextField.defaultTextFormat = new TextFormat("Arial", 14);
			addChild(statusTextField);
			
			// Create authenticate button
			authenticateButton = new Sprite();
			authenticateButton.graphics.beginFill(0x0066CC);
			authenticateButton.graphics.drawRoundRect(0, 0, 200, 50, 10, 10);
			authenticateButton.graphics.endFill();
			authenticateButton.x = 150;
			authenticateButton.y = 360;
			authenticateButton.buttonMode = true;
			authenticateButton.addEventListener(MouseEvent.CLICK, onAuthenticateClick);
			addChild(authenticateButton);
			
			var buttonLabel:TextField = new TextField();
			buttonLabel.text = "Authenticate";
			buttonLabel.selectable = false;
			buttonLabel.width = 200;
			buttonLabel.height = 50;
			buttonLabel.x = 50;
			buttonLabel.y = 15;
			buttonLabel.defaultTextFormat = new TextFormat("Arial", 16, 0xFFFFFF, true, null, null, null, null, "center");
			authenticateButton.addChild(buttonLabel);
		}
		
		private function checkBiometricAvailability():void
		{
			statusTextField.appendText("Checking biometric availability...\n");
			
			if (biometricExtension.isAvailable())
			{
				var type:String = biometricExtension.getBiometricType();
				statusTextField.appendText("✓ Biometric authentication is available\n");
				statusTextField.appendText("Type: " + type + "\n");
				statusTextField.appendText("\nClick 'Authenticate' to start biometric authentication.\n");
			}
			else
			{
				statusTextField.appendText("✗ Biometric authentication is not available\n");
				statusTextField.appendText("Please ensure:\n");
				statusTextField.appendText("- Device has biometric hardware\n");
				statusTextField.appendText("- Biometric is enrolled on the device\n");
				statusTextField.appendText("- App has proper permissions\n");
			}
		}
		
		private function onAuthenticateClick(event:MouseEvent):void
		{
			if (!biometricExtension.isAvailable())
			{
				statusTextField.appendText("\nCannot authenticate: Biometric not available\n");
				return;
			}
			
			statusTextField.appendText("\nStarting authentication...\n");
			biometricExtension.authenticate("Please authenticate to login to the app", "Cancel");
		}
		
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
		
		private function dispose():void
		{
			if (biometricExtension)
			{
				biometricExtension.removeEventListener(StatusEvent.STATUS, onBiometricStatus);
				biometricExtension.dispose();
			}
		}
	}
}

