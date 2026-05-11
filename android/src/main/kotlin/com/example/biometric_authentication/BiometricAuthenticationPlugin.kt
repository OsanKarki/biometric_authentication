package com.example.biometric_authentication

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

class BiometricAuthenticationPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
  private lateinit var channel: MethodChannel
  private var applicationContext: Context? = null
  private var activity: FragmentActivity? = null
  private var pendingAuthResult: Result? = null

  override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
    applicationContext = flutterPluginBinding.applicationContext
    channel = MethodChannel(flutterPluginBinding.binaryMessenger, "biometric_authentication")
    channel.setMethodCallHandler(this)
  }

  override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
    channel.setMethodCallHandler(null)
    applicationContext = null
  }

  override fun onAttachedToActivity(binding: ActivityPluginBinding) {
    activity = binding.activity as? FragmentActivity
  }

  override fun onDetachedFromActivityForConfigChanges() {
    activity = null
  }

  override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
    activity = binding.activity as? FragmentActivity
  }

  override fun onDetachedFromActivity() {
    activity = null
  }

  override fun onMethodCall(call: MethodCall, result: Result) {
    when (call.method) {
      "getPlatformVersion" -> result.success("Android ${Build.VERSION.RELEASE}")
      "isDeviceSupported" -> result.success(isDeviceSupported())
      "canCheckBiometrics" -> result.success(canCheckBiometrics())
      "getAvailableBiometrics" -> result.success(getAvailableBiometrics())
      "authenticate" -> handleAuthenticate(call, result)
      else -> result.notImplemented()
    }
  }

  private fun isDeviceSupported(): Boolean {
    val ctx = applicationContext ?: return false
    val bm = BiometricManager.from(ctx)
    return isSuccess(bm.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG)) ||
      isSuccess(bm.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK))
  }

  private fun canCheckBiometrics(): Boolean {
    val ctx = applicationContext ?: return false
    val bm = BiometricManager.from(ctx)
    return isSuccess(bm.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_STRONG)) ||
      isSuccess(bm.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK))
  }

  private fun isSuccess(code: Int): Boolean = code == BiometricManager.BIOMETRIC_SUCCESS

  private fun getAvailableBiometrics(): List<String> {
    val ctx = applicationContext ?: return emptyList()
    val pm = ctx.packageManager
    val out = ArrayList<String>()
    if (pm.hasSystemFeature(PackageManager.FEATURE_FACE)) {
      out.add("face")
    }
    if (pm.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT)) {
      out.add("fingerprint")
    }
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
      pm.hasSystemFeature(PackageManager.FEATURE_IRIS)
    ) {
      out.add("iris")
    }
    return out
  }

  private fun handleAuthenticate(call: MethodCall, result: Result) {
    @Suppress("UNCHECKED_CAST")
    val args = call.arguments as? Map<String, Any?> ?: emptyMap()
    val reason = args["localizedReason"] as? String
    if (reason.isNullOrBlank()) {
      result.error("badArgs", "localizedReason is required", null)
      return
    }
    if (pendingAuthResult != null) {
      result.error("authInProgress", "Another authentication flow is already active", null)
      return
    }

    val act = activity
    if (act == null || act.isFinishing) {
      result.success(
        mapOf(
          "success" to false,
          "errorCode" to "noActivity",
          "errorMessage" to "Host activity must be a FlutterFragmentActivity for biometric auth.",
        ),
      )
      return
    }

    val useDeviceCredential = args["useDeviceCredential"] == true
    val authenticators = if (useDeviceCredential && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
      BiometricManager.Authenticators.BIOMETRIC_STRONG or
        BiometricManager.Authenticators.BIOMETRIC_WEAK or
        BiometricManager.Authenticators.DEVICE_CREDENTIAL
    } else {
      BiometricManager.Authenticators.BIOMETRIC_STRONG or BiometricManager.Authenticators.BIOMETRIC_WEAK
    }

    val ctx = applicationContext ?: run {
      result.success(
        mapOf(
          "success" to false,
          "errorCode" to "notAvailable",
          "errorMessage" to "Application context unavailable.",
        ),
      )
      return
    }

    val bm = BiometricManager.from(ctx)
    val can = bm.canAuthenticate(authenticators)
    if (!isSuccess(can)) {
      result.success(
        mapOf(
          "success" to false,
          "errorCode" to biometricManagerErrorToCode(can),
          "errorMessage" to biometricManagerErrorToMessage(can),
        ),
      )
      return
    }

    pendingAuthResult = result
    val executor = ContextCompat.getMainExecutor(act)
    val title = (args["signInTitle"] as? String)?.takeIf { it.isNotBlank() } ?: "Authenticate"
    val subtitle = args["signInSubtitle"] as? String
    val cancelText = (args["cancelButton"] as? String)?.takeIf { it.isNotBlank() } ?: "Cancel"

    val builder = BiometricPrompt.PromptInfo.Builder()
      .setTitle(title)
      .setDescription(reason)
      .setAllowedAuthenticators(authenticators)

    if (subtitle != null && subtitle.isNotBlank()) {
      builder.setSubtitle(subtitle)
    }

    if (useDeviceCredential && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
      builder.setConfirmationRequired(false)
    } else {
      builder.setNegativeButtonText(cancelText)
    }

    val promptInfo = builder.build()
    val prompt = BiometricPrompt(
      act,
      executor,
      object : BiometricPrompt.AuthenticationCallback() {
        override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
          finishAuth(
            mapOf(
              "success" to false,
              "errorCode" to biometricPromptErrorToCode(errorCode),
              "errorMessage" to errString.toString(),
            ),
          )
        }

        override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
          finishAuth(mapOf("success" to true))
        }

        override fun onAuthenticationFailed() {
          // Allow retry; do not complete until success or terminal error.
        }
      },
    )

    prompt.authenticate(promptInfo)
  }

  private fun finishAuth(payload: Map<String, Any?>) {
    val pending = pendingAuthResult ?: return
    pendingAuthResult = null
    pending.success(payload)
  }

  private fun biometricManagerErrorToCode(code: Int): String = when (code) {
    BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE -> "notAvailable"
    BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE -> "notAvailable"
    BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED -> "notEnrolled"
    BiometricManager.BIOMETRIC_ERROR_SECURITY_UPDATE_REQUIRED -> "notAvailable"
    BiometricManager.BIOMETRIC_ERROR_UNSUPPORTED -> "notAvailable"
    BiometricManager.BIOMETRIC_STATUS_UNKNOWN -> "unknown"
    else -> "notAvailable"
  }

  private fun biometricManagerErrorToMessage(code: Int): String = when (code) {
    BiometricManager.BIOMETRIC_ERROR_NONE_ENROLLED -> "No biometrics enrolled on this device."
    BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE -> "Biometric hardware is temporarily unavailable."
    BiometricManager.BIOMETRIC_ERROR_NO_HARDWARE -> "No biometric hardware is available."
    else -> "Biometric authentication is not available."
  }

  private fun biometricPromptErrorToCode(errorCode: Int): String = when (errorCode) {
    BiometricPrompt.ERROR_USER_CANCELED,
    BiometricPrompt.ERROR_NEGATIVE_BUTTON,
    -> "cancelled"
    BiometricPrompt.ERROR_LOCKOUT,
    BiometricPrompt.ERROR_LOCKOUT_PERMANENT,
    -> "lockedOut"
    BiometricPrompt.ERROR_NO_BIOMETRICS -> "notEnrolled"
    BiometricPrompt.ERROR_NO_SPACE -> "unknown"
    BiometricPrompt.ERROR_TIMEOUT -> "cancelled"
    BiometricPrompt.ERROR_UNABLE_TO_PROCESS -> "unknown"
    BiometricPrompt.ERROR_NO_DEVICE_CREDENTIAL -> "notEnrolled"
    BiometricPrompt.ERROR_CANCELED -> "cancelled"
    BiometricPrompt.ERROR_VENDOR -> "unknown"
    else -> "unknown"
  }
}
