#include "biometric_authentication_plugin.h"

#include <windows.h>

#include <VersionHelpers.h>

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <sstream>

namespace biometric_authentication {

namespace {

flutter::EncodableMap AuthNotSupportedMap() {
  return flutter::EncodableMap{
      {flutter::EncodableValue("success"), flutter::EncodableValue(false)},
      {flutter::EncodableValue("errorCode"), flutter::EncodableValue("notSupported")},
      {flutter::EncodableValue("errorMessage"),
       flutter::EncodableValue(
           "Biometric authentication is not supported on this platform.")},
  };
}

}  // namespace

void BiometricAuthenticationPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows *registrar) {
  auto channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          registrar->messenger(), "biometric_authentication",
          &flutter::StandardMethodCodec::GetInstance());

  auto plugin = std::make_unique<BiometricAuthenticationPlugin>();

  channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto &call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  registrar->AddPlugin(std::move(plugin));
}

BiometricAuthenticationPlugin::BiometricAuthenticationPlugin() {}

BiometricAuthenticationPlugin::~BiometricAuthenticationPlugin() {}

void BiometricAuthenticationPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue> &method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  const std::string &method = method_call.method_name();

  if (method.compare("getPlatformVersion") == 0) {
    std::ostringstream version_stream;
    version_stream << "Windows ";
    if (IsWindows10OrGreater()) {
      version_stream << "10+";
    } else if (IsWindows8OrGreater()) {
      version_stream << "8";
    } else if (IsWindows7OrGreater()) {
      version_stream << "7";
    }
    result->Success(flutter::EncodableValue(version_stream.str()));
    return;
  }

  if (method.compare("isDeviceSupported") == 0 ||
      method.compare("canCheckBiometrics") == 0) {
    result->Success(flutter::EncodableValue(false));
    return;
  }

  if (method.compare("getAvailableBiometrics") == 0) {
    result->Success(flutter::EncodableValue(flutter::EncodableList{}));
    return;
  }

  if (method.compare("authenticate") == 0) {
    result->Success(flutter::EncodableValue(AuthNotSupportedMap()));
    return;
  }

  result->NotImplemented();
}

}  // namespace biometric_authentication
