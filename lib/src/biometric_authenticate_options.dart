/// Options passed to the system authentication UI.
class BiometricAuthenticateOptions {
  const BiometricAuthenticateOptions({
    required this.localizedReason,
    this.signInTitle,
    this.signInSubtitle,
    this.cancelButton,
    this.useDeviceCredential = false,
  });

  /// Shown to the user as the reason for authentication (required).
  final String localizedReason;

  /// Android: dialog title. iOS/macOS: unused (system uses app name where applicable).
  final String? signInTitle;

  /// Android: dialog subtitle.
  final String? signInSubtitle;

  /// Android: negative button label. iOS: cancel button title when applicable.
  final String? cancelButton;

  /// When true, allows the device PIN/pattern/password as fallback where the OS supports it
  /// (Android 11+ for [BiometricPrompt]; iOS uses device-owner authentication policy when enabled).
  final bool useDeviceCredential;

  Map<String, Object?> toArgumentMap() {
    return <String, Object?>{
      'localizedReason': localizedReason,
      if (signInTitle != null) 'signInTitle': signInTitle,
      if (signInSubtitle != null) 'signInSubtitle': signInSubtitle,
      if (cancelButton != null) 'cancelButton': cancelButton,
      'useDeviceCredential': useDeviceCredential,
    };
  }
}
