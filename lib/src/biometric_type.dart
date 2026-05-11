/// Biometric hardware or capability reported by the host OS.
enum BiometricType {
  face,
  fingerprint,
  iris,
  strong,
  weak,
  unknown;

  static BiometricType fromRaw(String raw) {
    switch (raw) {
      case 'face':
        return BiometricType.face;
      case 'fingerprint':
        return BiometricType.fingerprint;
      case 'iris':
        return BiometricType.iris;
      case 'strong':
        return BiometricType.strong;
      case 'weak':
        return BiometricType.weak;
      default:
        return BiometricType.unknown;
    }
  }
}
