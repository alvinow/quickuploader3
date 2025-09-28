import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Secure storage service for Flutter Web
/// Implements best practices for storing sensitive data on the web
class SecureStorageService {
  static const String _keyPrefix = 'secure_';
  static const String _saltKey = '${_keyPrefix}salt';
  static const String _rememberMeTokenKey = '${_keyPrefix}remember_token';
  static const String _refreshTokenKey = '${_keyPrefix}refresh_token';
  static const String _userEmailKey = '${_keyPrefix}user_email';
  static const String _expirationKey = '${_keyPrefix}expiration';

  static SecureStorageService? _instance;
  static SecureStorageService get instance => _instance ??= SecureStorageService._();

  SecureStorageService._();

  SharedPreferences? _prefs;

  /// Initialize the secure storage service
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Generate a secure random salt for encryption
  String _generateSalt() {
    final random = Random.secure();
    final saltBytes = Uint8List(32); // 256 bits
    for (int i = 0; i < saltBytes.length; i++) {
      saltBytes[i] = random.nextInt(256);
    }
    return base64.encode(saltBytes);
  }

  /// Get or create a salt for encryption
  Future<String> _getSalt() async {
    await init();
    String? salt = _prefs!.getString(_saltKey);
    if (salt == null) {
      salt = _generateSalt();
      await _prefs!.setString(_saltKey, salt);
    }
    return salt;
  }

  /// Create encryption key from salt and a device-specific identifier
  Future<List<int>> _getEncryptionKey() async {
    final salt = await _getSalt();
    // Use a combination of salt and browser fingerprint for key derivation
    final keyMaterial = '$salt${_getBrowserFingerprint()}';
    final bytes = utf8.encode(keyMaterial);
    final digest = sha256.convert(bytes);
    return digest.bytes;
  }

  /// Get a basic browser fingerprint (not for tracking, just for key derivation)
  String _getBrowserFingerprint() {
    // Simple browser fingerprint - combine available properties
    final userAgent = kIsWeb ? 'web' : 'unknown';
    final language = 'en'; // Could use window.navigator.language in web
    final timezone = DateTime.now().timeZoneOffset.inMinutes.toString();
    return '$userAgent-$language-$timezone';
  }

  /// Simple XOR encryption (sufficient for web localStorage obfuscation)
  List<int> _encrypt(String data, List<int> key) {
    final dataBytes = utf8.encode(data);
    final encrypted = <int>[];
    for (int i = 0; i < dataBytes.length; i++) {
      encrypted.add(dataBytes[i] ^ key[i % key.length]);
    }
    return encrypted;
  }

  /// Simple XOR decryption
  String _decrypt(List<int> encryptedData, List<int> key) {
    final decrypted = <int>[];
    for (int i = 0; i < encryptedData.length; i++) {
      decrypted.add(encryptedData[i] ^ key[i % key.length]);
    }
    return utf8.decode(decrypted);
  }

  /// Store encrypted data
  Future<void> _storeEncrypted(String key, String data) async {
    await init();
    final encryptionKey = await _getEncryptionKey();
    final encrypted = _encrypt(data, encryptionKey);
    final encodedData = base64.encode(encrypted);
    await _prefs!.setString(key, encodedData);
  }

  /// Retrieve and decrypt data
  Future<String?> _retrieveEncrypted(String key) async {
    await init();
    final encodedData = _prefs!.getString(key);
    if (encodedData == null) return null;

    try {
      final encryptionKey = await _getEncryptionKey();
      final encrypted = base64.decode(encodedData);
      return _decrypt(encrypted, encryptionKey);
    } catch (e) {
      if (kDebugMode) {
        print('🔒 SecureStorageService: Failed to decrypt data for key $key: $e');
      }
      // If decryption fails, remove the corrupted data
      await _prefs!.remove(key);
      return null;
    }
  }

  /// Store remember me token with expiration
  Future<void> storeRememberMeToken({
    required String refreshToken,
    required String userEmail,
    Duration expiration = const Duration(days: 30),
  }) async {
    try {
      final expirationTime = DateTime.now().add(expiration);

      // Store the refresh token (encrypted)
      await _storeEncrypted(_refreshTokenKey, refreshToken);

      // Store user email (encrypted)
      await _storeEncrypted(_userEmailKey, userEmail);

      // Store expiration time (not encrypted - it's not sensitive)
      await _prefs!.setString(_expirationKey, expirationTime.toIso8601String());

      // Store a flag that remember me is enabled
      await _prefs!.setBool(_rememberMeTokenKey, true);

      if (kDebugMode) {
        print('🔒 SecureStorageService: Remember me token stored successfully');
        print('🔒 Expiration: ${expirationTime.toIso8601String()}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('🔒 SecureStorageService: Failed to store remember me token: $e');
      }
      rethrow;
    }
  }

  /// Check if remember me token exists and is valid
  Future<bool> hasValidRememberMeToken() async {
    try {
      await init();

      // Check if remember me flag exists
      final hasRememberMe = _prefs!.getBool(_rememberMeTokenKey) ?? false;
      if (!hasRememberMe) return false;

      // Check expiration
      final expirationString = _prefs!.getString(_expirationKey);
      if (expirationString == null) return false;

      final expiration = DateTime.parse(expirationString);
      if (DateTime.now().isAfter(expiration)) {
        // Token expired, clean up
        await clearRememberMeToken();
        return false;
      }

      // Check if we have the required data
      final refreshToken = await _retrieveEncrypted(_refreshTokenKey);
      final userEmail = await _retrieveEncrypted(_userEmailKey);

      return refreshToken != null && userEmail != null;
    } catch (e) {
      if (kDebugMode) {
        print('🔒 SecureStorageService: Error checking remember me token: $e');
      }
      return false;
    }
  }

  /// Get stored remember me data
  Future<RememberMeData?> getRememberMeData() async {
    try {
      if (!await hasValidRememberMeToken()) return null;

      final refreshToken = await _retrieveEncrypted(_refreshTokenKey);
      final userEmail = await _retrieveEncrypted(_userEmailKey);

      if (refreshToken == null || userEmail == null) return null;

      return RememberMeData(
        refreshToken: refreshToken,
        userEmail: userEmail,
      );
    } catch (e) {
      if (kDebugMode) {
        print('🔒 SecureStorageService: Error retrieving remember me data: $e');
      }
      return null;
    }
  }

  /// Clear remember me token and associated data
  Future<void> clearRememberMeToken() async {
    try {
      await init();
      await Future.wait([
        _prefs!.remove(_rememberMeTokenKey),
        _prefs!.remove(_refreshTokenKey),
        _prefs!.remove(_userEmailKey),
        _prefs!.remove(_expirationKey),
      ]);

      if (kDebugMode) {
        print('🔒 SecureStorageService: Remember me token cleared');
      }
    } catch (e) {
      if (kDebugMode) {
        print('🔒 SecureStorageService: Error clearing remember me token: $e');
      }
    }
  }

  /// Update refresh token (for token rotation)
  Future<void> updateRefreshToken(String newRefreshToken) async {
    try {
      if (!await hasValidRememberMeToken()) {
        if (kDebugMode) {
          print('🔒 SecureStorageService: No valid remember me token to update');
        }
        return;
      }

      await _storeEncrypted(_refreshTokenKey, newRefreshToken);

      if (kDebugMode) {
        print('🔒 SecureStorageService: Refresh token updated successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('🔒 SecureStorageService: Failed to update refresh token: $e');
      }
      rethrow;
    }
  }

  /// Clear all secure storage data
  Future<void> clearAll() async {
    try {
      await init();
      final keys = _prefs!.getKeys().where((key) => key.startsWith(_keyPrefix));
      await Future.wait(keys.map((key) => _prefs!.remove(key)));

      if (kDebugMode) {
        print('🔒 SecureStorageService: All secure data cleared');
      }
    } catch (e) {
      if (kDebugMode) {
        print('🔒 SecureStorageService: Error clearing all data: $e');
      }
    }
  }

  /// Get time until token expires
  Future<Duration?> getTimeUntilExpiration() async {
    try {
      await init();
      final expirationString = _prefs!.getString(_expirationKey);
      if (expirationString == null) return null;

      final expiration = DateTime.parse(expirationString);
      final now = DateTime.now();

      if (now.isAfter(expiration)) return Duration.zero;

      return expiration.difference(now);
    } catch (e) {
      if (kDebugMode) {
        print('🔒 SecureStorageService: Error getting expiration time: $e');
      }
      return null;
    }
  }
}

/// Data class for remember me information
class RememberMeData {
  final String refreshToken;
  final String userEmail;

  const RememberMeData({
    required this.refreshToken,
    required this.userEmail,
  });

  @override
  String toString() {
    return 'RememberMeData(userEmail: $userEmail, refreshToken: [HIDDEN])';
  }
}