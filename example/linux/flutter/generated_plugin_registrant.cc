//
//  Generated file. Do not edit.
//

// clang-format off

#include "generated_plugin_registrant.h"

#include <biometric_authentication/biometric_authentication_plugin.h>

void fl_register_plugins(FlPluginRegistry* registry) {
  g_autoptr(FlPluginRegistrar) biometric_authentication_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "BiometricAuthenticationPlugin");
  biometric_authentication_plugin_register_with_registrar(biometric_authentication_registrar);
}
