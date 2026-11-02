import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/security/biometric_service.dart';

class SecurityProvider extends ChangeNotifier {
  static const String _biometricEnabledKey = 'security_biometric_enabled';
  static const String _pinKey = 'security_pin_code';
  static const String _pinEnabledKey = 'security_pin_enabled';

  final BiometricService _biometricService = BiometricService();

  bool _isLocked = false;
  bool _isBiometricEnabled = false;
  bool _isPinEnabled = false;
  String? _savedPin;
  bool _hasBiometricsHardware = false;

  bool get isLocked => _isLocked;
  bool get isBiometricEnabled => _isBiometricEnabled;
  bool get isPinEnabled => _isPinEnabled;
  bool get isSecurityEnabled => _isBiometricEnabled || _isPinEnabled;
  bool get hasBiometricsHardware => _hasBiometricsHardware;

  SecurityProvider() {
    _init();
  }

  Future<void> _init() async {
    _hasBiometricsHardware = await _biometricService.isBiometricAvailable();
    final prefs = await SharedPreferences.getInstance();
    _isBiometricEnabled = prefs.getBool(_biometricEnabledKey) ?? false;
    _isPinEnabled = prefs.getBool(_pinEnabledKey) ?? false;
    _savedPin = prefs.getString(_pinKey);

    if (isSecurityEnabled) {
      _isLocked = true;
    }
    notifyListeners();
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    if (enabled) {
      final success = await _biometricService.authenticate();
      if (!success) return;
    }
    _isBiometricEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricEnabledKey, enabled);
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    _savedPin = pin;
    _isPinEnabled = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
    await prefs.setBool(_pinEnabledKey, true);
    notifyListeners();
  }

  Future<void> disablePin() async {
    _isPinEnabled = false;
    _savedPin = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinKey);
    await prefs.setBool(_pinEnabledKey, false);
    notifyListeners();
  }

  bool verifyPin(String enteredPin) {
    if (_savedPin != null && _savedPin == enteredPin) {
      _isLocked = false;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> authenticateBiometric() async {
    if (!_isBiometricEnabled) return false;
    final success = await _biometricService.authenticate();
    if (success) {
      _isLocked = false;
      notifyListeners();
    }
    return success;
  }

  void lockApp() {
    if (isSecurityEnabled) {
      _isLocked = true;
      notifyListeners();
    }
  }

  void unlock() {
    _isLocked = false;
    notifyListeners();
  }
}

