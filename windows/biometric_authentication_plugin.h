#ifndef FLUTTER_PLUGIN_BIOMETRIC_AUTHENTICATION_PLUGIN_H_
#define FLUTTER_PLUGIN_BIOMETRIC_AUTHENTICATION_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

namespace biometric_authentication {

class BiometricAuthenticationPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  BiometricAuthenticationPlugin();

  virtual ~BiometricAuthenticationPlugin();

  // Disallow copy and assign.
  BiometricAuthenticationPlugin(const BiometricAuthenticationPlugin&) = delete;
  BiometricAuthenticationPlugin& operator=(const BiometricAuthenticationPlugin&) = delete;

  // Called when a method is called on this plugin's channel from Dart.
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
};

}  // namespace biometric_authentication

#endif  // FLUTTER_PLUGIN_BIOMETRIC_AUTHENTICATION_PLUGIN_H_
