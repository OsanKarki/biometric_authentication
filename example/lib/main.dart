import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:biometric_authentication/biometric_authentication.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _plugin = BiometricAuthentication();

  bool _loading = true;
  bool _deviceSupported = false;
  bool _canCheck = false;
  List<BiometricType> _biometrics = const [];
  String _lastMessage = '';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _lastMessage = '';
    });
    try {
      final supported = await _plugin.isDeviceSupported();
      final canCheck = await _plugin.canCheckBiometrics();
      final types = await _plugin.getAvailableBiometrics();
      if (!mounted) return;
      setState(() {
        _deviceSupported = supported;
        _canCheck = canCheck;
        _biometrics = types;
        _loading = false;
      });
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() {
        _lastMessage = e.message ?? e.code;
        _loading = false;
      });
    }
  }

  Future<void> _authenticate() async {
    setState(() => _lastMessage = '');
    try {
      final result = await _plugin.authenticate(
        const BiometricAuthenticateOptions(
          localizedReason: 'Please authenticate to continue',
          signInTitle: 'Biometric example',
          cancelButton: 'Cancel',
        ),
      );
      if (!mounted) return;
      if (result.success) {
        setState(() => _lastMessage = 'Authenticated successfully.');
      } else {
        setState(
          () => _lastMessage = '${result.errorCode ?? 'error'}: ${result.errorMessage ?? ''}',
        );
      }
    } on PlatformException catch (e) {
      if (!mounted) return;
      setState(() => _lastMessage = e.message ?? e.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Biometric plugin example'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  children: [
                    Text('Device supports biometrics: $_deviceSupported'),
                    Text('Can check biometrics: $_canCheck'),
                    const SizedBox(height: 12),
                    Text('Available: ${_biometrics.map((e) => e.name).join(', ').ifEmpty('none')}'),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _canCheck ? _authenticate : null,
                      child: const Text('Authenticate'),
                    ),
                    TextButton(onPressed: _refresh, child: const Text('Refresh status')),
                    if (_lastMessage.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(_lastMessage),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
