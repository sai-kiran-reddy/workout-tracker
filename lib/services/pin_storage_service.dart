import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinStorageService {
  static final _storage = FlutterSecureStorage();

  /// Checks if a PIN exists in secure storage
  static Future<bool> hasPin() async {
    final pin = await _storage.read(key: 'userPin');
    return pin != null && pin.isNotEmpty;
  }

  /// Saves/Updates the PIN in secure storage
  static Future<void> savePin(String pin) async {
    await _storage.write(key: 'userPin', value: pin);
  }

  /// Validates entered PIN against stored PIN
  static Future<bool> validatePin(String inputPin) async {
    final storedPin = await _storage.read(key: 'userPin');
    return storedPin == inputPin;
  }

  /// Clears the stored PIN completely — only use for PIN reset or account deletion
  static Future<void> clearPin() async {
    await _storage.delete(key: 'userPin');
  }
}
