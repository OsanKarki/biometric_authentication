#include "include/biometric_authentication/biometric_authentication_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "biometric_authentication_plugin.h"

void BiometricAuthenticationPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  biometric_authentication::BiometricAuthenticationPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
