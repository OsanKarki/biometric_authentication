import Cocoa
import FlutterMacOS
import LocalAuthentication

public class BiometricAuthenticationPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "biometric_authentication",
      binaryMessenger: registrar.messenger
    )
    let instance = BiometricAuthenticationPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getPlatformVersion":
      result("macOS " + ProcessInfo.processInfo.operatingSystemVersionString)
    case "isDeviceSupported":
      result(isDeviceSupported())
    case "canCheckBiometrics":
      result(canCheckBiometrics())
    case "getAvailableBiometrics":
      result(getAvailableBiometrics())
    case "authenticate":
      authenticate(call: call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func isDeviceSupported() -> Bool {
    let context = LAContext()
    var error: NSError?
    return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
  }

  private func canCheckBiometrics() -> Bool {
    isDeviceSupported()
  }

  private func getAvailableBiometrics() -> [String] {
    let context = LAContext()
    var error: NSError?
    guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
      return []
    }
    if #available(macOS 10.13, *) {
      switch context.biometryType {
      case .none:
        return []
      case .touchID:
        return ["fingerprint"]
      case .faceID:
        return ["face"]
      @unknown default:
        return []
      }
    }
    return ["fingerprint"]
  }

  private func authenticate(call: FlutterMethodCall, result: @escaping FlutterResult) {
    let args = call.arguments as? [String: Any]
    guard let reason = args?["localizedReason"] as? String, !reason.isEmpty else {
      result(
        FlutterError(code: "badArgs", message: "localizedReason is required", details: nil)
      )
      return
    }

    let useDeviceCredential = (args?["useDeviceCredential"] as? Bool) ?? false
    let policy: LAPolicy =
      useDeviceCredential ? .deviceOwnerAuthentication : .deviceOwnerAuthenticationWithBiometrics

    let context = LAContext()
    if let cancel = args?["cancelButton"] as? String, !cancel.isEmpty {
      context.localizedCancelTitle = cancel
    }

    var error: NSError?
    guard context.canEvaluatePolicy(policy, error: &error) else {
      result([
        "success": false,
        "errorCode": mapNsErrorToCode(error),
        "errorMessage": error?.localizedDescription ?? "Biometric authentication is not available.",
      ] as [String: Any?])
      return
    }

    context.evaluatePolicy(policy, localizedReason: reason) { success, evalError in
      DispatchQueue.main.async {
        if success {
          result(["success": true])
          return
        }
        if let laError = evalError as? LAError {
          result([
            "success": false,
            "errorCode": self.mapLAErrorCode(laError.code),
            "errorMessage": laError.localizedDescription,
          ] as [String: Any?])
          return
        }
        result([
          "success": false,
          "errorCode": "unknown",
          "errorMessage": evalError?.localizedDescription ?? "Authentication failed.",
        ] as [String: Any?])
      }
    }
  }

  private func mapNsErrorToCode(_ error: NSError?) -> String {
    guard let error = error else { return "notAvailable" }
    if let laError = error as? LAError {
      return mapLAErrorCode(laError.code)
    }
    return "notAvailable"
  }

  private func mapLAErrorCode(_ code: LAError.Code) -> String {
    switch code {
    case .authenticationFailed:
      return "authenticationFailed"
    case .userCancel:
      return "cancelled"
    case .userFallback:
      return "userFallback"
    case .systemCancel:
      return "cancelled"
    case .passcodeNotSet:
      return "passcodeNotSet"
    case .biometryNotAvailable:
      return "notAvailable"
    case .biometryNotEnrolled:
      return "notEnrolled"
    case .biometryLockout:
      return "lockedOut"
    @unknown default:
      return "unknown"
    }
  }
}
