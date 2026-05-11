#include "include/biometric_authentication/biometric_authentication_plugin.h"

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#include <sys/utsname.h>

#include <cstring>

#include "biometric_authentication_plugin_private.h"

#define BIOMETRIC_AUTHENTICATION_PLUGIN(obj) \
  (G_TYPE_CHECK_INSTANCE_CAST((obj), biometric_authentication_plugin_get_type(), \
                              BiometricAuthenticationPlugin))

struct _BiometricAuthenticationPlugin {
  GObject parent_instance;
};

G_DEFINE_TYPE(BiometricAuthenticationPlugin, biometric_authentication_plugin, g_object_get_type())

static FlMethodResponse* false_bool_response() {
  g_autoptr(FlValue) val = fl_value_new_bool(FALSE);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(val));
}

static FlMethodResponse* empty_list_response() {
  g_autoptr(FlValue) list = fl_value_new_list();
  return FL_METHOD_RESPONSE(fl_method_success_response_new(list));
}

static FlMethodResponse* auth_not_supported_map() {
  g_autoptr(FlValue) map = fl_value_new_map();
  fl_value_set_string_take(map, "success", fl_value_new_bool(FALSE));
  fl_value_set_string_take(map, "errorCode", fl_value_new_string("notSupported"));
  fl_value_set_string_take(
      map, "errorMessage",
      fl_value_new_string("Biometric authentication is not supported on this platform."));
  return FL_METHOD_RESPONSE(fl_method_success_response_new(map));
}

static void biometric_authentication_plugin_handle_method_call(
    BiometricAuthenticationPlugin* self,
    FlMethodCall* method_call) {
  g_autoptr(FlMethodResponse) response = nullptr;

  const gchar* method = fl_method_call_get_name(method_call);

  if (strcmp(method, "getPlatformVersion") == 0) {
    response = get_platform_version();
  } else if (strcmp(method, "isDeviceSupported") == 0 ||
             strcmp(method, "canCheckBiometrics") == 0) {
    response = false_bool_response();
  } else if (strcmp(method, "getAvailableBiometrics") == 0) {
    response = empty_list_response();
  } else if (strcmp(method, "authenticate") == 0) {
    response = auth_not_supported_map();
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  fl_method_call_respond(method_call, response, nullptr);
}

FlMethodResponse* get_platform_version() {
  struct utsname uname_data = {};
  uname(&uname_data);
  g_autofree gchar* version = g_strdup_printf("Linux %s", uname_data.version);
  g_autoptr(FlValue) result = fl_value_new_string(version);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
}

static void biometric_authentication_plugin_dispose(GObject* object) {
  G_OBJECT_CLASS(biometric_authentication_plugin_parent_class)->dispose(object);
}

static void biometric_authentication_plugin_class_init(BiometricAuthenticationPluginClass* klass) {
  G_OBJECT_CLASS(klass)->dispose = biometric_authentication_plugin_dispose;
}

static void biometric_authentication_plugin_init(BiometricAuthenticationPlugin* self) {}

static void method_call_cb(FlMethodChannel* channel, FlMethodCall* method_call,
                           gpointer user_data) {
  BiometricAuthenticationPlugin* plugin = BIOMETRIC_AUTHENTICATION_PLUGIN(user_data);
  biometric_authentication_plugin_handle_method_call(plugin, method_call);
}

void biometric_authentication_plugin_register_with_registrar(FlPluginRegistrar* registrar) {
  BiometricAuthenticationPlugin* plugin = BIOMETRIC_AUTHENTICATION_PLUGIN(
      g_object_new(biometric_authentication_plugin_get_type(), nullptr));

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel =
      fl_method_channel_new(fl_plugin_registrar_get_messenger(registrar),
                            "biometric_authentication",
                            FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(channel, method_call_cb,
                                            g_object_ref(plugin),
                                            g_object_unref);

  g_object_unref(plugin);
}
