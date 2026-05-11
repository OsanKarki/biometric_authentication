/// Outcome of a biometric (or device credential) authentication prompt.
class BiometricAuthenticateResult {
  const BiometricAuthenticateResult({
    required this.success,
    this.errorCode,
    this.errorMessage,
  });

  final bool success;
  final String? errorCode;
  final String? errorMessage;

  factory BiometricAuthenticateResult.fromMap(Map<Object?, Object?> map) {
    final success = map['success'] == true;
    final code = map['errorCode'] as String?;
    final message = map['errorMessage'] as String?;
    return BiometricAuthenticateResult(
      success: success,
      errorCode: code,
      errorMessage: message,
    );
  }
}
