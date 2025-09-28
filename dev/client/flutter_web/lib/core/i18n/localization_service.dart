import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/dio_client.dart';

class LocalizationService extends ChangeNotifier {
  static const String _languageKey = 'selected_language';
  static const String _cachePrefix = 'language_pack_';
  static const String _versionPrefix = 'language_version_';

  static LocalizationService? _instance;
  static LocalizationService get instance {
    _instance ??= LocalizationService._internal();
    return _instance!;
  }

  // Current language settings
  String _currentLanguage = 'en';
  String _fallbackLanguage = 'en';
  Map<String, String> _currentKeys = {};
  Map<String, String> _fallbackKeys = {};
  List<AvailableLanguage> _availableLanguages = [
    AvailableLanguage(code: 'en', name: 'English', version: '1.0.0'),
    AvailableLanguage(code: 'es', name: 'Español', version: '1.0.0'),
    AvailableLanguage(code: 'fr', name: 'Français', version: '1.0.0'),
    AvailableLanguage(code: 'de', name: 'Deutsch', version: '1.0.0'),
    AvailableLanguage(code: 'id', name: 'Bahasa Indonesia', version: '1.0.0'),
  ];

  bool _isLoading = false;
  String? _error;

  LocalizationService._internal() {
    // Initialize with default language pack immediately
    _currentKeys = _getDefaultLanguagePack();
    _fallbackKeys = _getDefaultLanguagePack();
  }

  // Getters
  String get currentLanguage => _currentLanguage;
  String get fallbackLanguage => _fallbackLanguage;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<AvailableLanguage> get availableLanguages => _availableLanguages;

  /// Initialize the localization service
  Future<void> initialize() async {
    _setLoading(true);

    try {
      // Load saved language preference
      await _loadSavedLanguage();

      // Load available languages from backend
      await _loadAvailableLanguages();

      // Load current language pack
      await _loadLanguagePack(_currentLanguage);

      // Load fallback language pack if different
      if (_fallbackLanguage != _currentLanguage) {
        await _loadLanguagePack(_fallbackLanguage, isFallback: true);
      }

      _error = null;
    } catch (e) {
      _error = 'Failed to initialize localization: ${e.toString()}';
      debugPrint(_error);

      // Load default language pack as fallback
      await _loadDefaultLanguagePack();
    } finally {
      _setLoading(false);
    }
  }

  /// Change the current language
  Future<bool> changeLanguage(String languageCode) async {
    debugPrint('🔄 LocalizationService: Changing language from $_currentLanguage to $languageCode');

    if (languageCode == _currentLanguage) {
      debugPrint('⚠️  LocalizationService: Language is already $languageCode, skipping');
      return true;
    }

    _setLoading(true);

    try {
      debugPrint('📦 LocalizationService: Loading language pack for $languageCode');
      // Load the new language pack
      await _loadLanguagePack(languageCode);

      debugPrint('💾 LocalizationService: Saving language preference: $languageCode');
      // Save the preference
      await _saveLanguagePreference(languageCode);

      _currentLanguage = languageCode;
      _error = null;

      debugPrint('🔔 LocalizationService: Notifying listeners of language change to $languageCode');
      debugPrint('📝 LocalizationService: Current keys count: ${_currentKeys.length}');
      debugPrint('🔑 LocalizationService: Testing keys:');
      debugPrint('   - auth.email: ${_currentKeys["auth.email"] ?? "NOT FOUND"}');
      debugPrint('   - auth.password: ${_currentKeys["auth.password"] ?? "NOT FOUND"}');
      debugPrint('   - auth.sign_in: ${_currentKeys["auth.sign_in"] ?? "NOT FOUND"}');
      debugPrint('   - auth.email_hint: ${_currentKeys["auth.email_hint"] ?? "NOT FOUND"}');
      debugPrint('   - auth.password_hint: ${_currentKeys["auth.password_hint"] ?? "NOT FOUND"}');

      notifyListeners();
      debugPrint('✅ LocalizationService: notifyListeners() completed');
      return true;
    } catch (e) {
      _error = 'Failed to change language: ${e.toString()}';
      debugPrint('❌ LocalizationService: Error changing language: $_error');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Get localized string by key
  String t(String key, {Map<String, dynamic>? params}) {
    String value = _currentKeys[key] ?? _fallbackKeys[key] ?? key;

    if (key == 'auth.welcome_back') {
      debugPrint('🔍 LocalizationService.t(): Key "$key" -> Value "$value" (Lang: $_currentLanguage)');
      debugPrint('🔍 LocalizationService.t(): _currentKeys["$key"] = ${_currentKeys[key]}');
      debugPrint('🔍 LocalizationService.t(): _fallbackKeys["$key"] = ${_fallbackKeys[key]}');
    }

    // Handle parameter substitution
    if (params != null) {
      params.forEach((paramKey, paramValue) {
        value = value.replaceAll('{$paramKey}', paramValue.toString());
      });
    }

    return value;
  }

  /// Get localized string with plural support
  String tp(String key, int count, {Map<String, dynamic>? params}) {
    String pluralKey;

    if (count == 0) {
      pluralKey = '${key}_zero';
    } else if (count == 1) {
      pluralKey = '${key}_one';
    } else {
      pluralKey = '${key}_other';
    }

    // Fallback to base key if plural form not found
    String value = _currentKeys[pluralKey] ??
                   _fallbackKeys[pluralKey] ??
                   _currentKeys[key] ??
                   _fallbackKeys[key] ??
                   key;

    Map<String, dynamic> allParams = {
      'count': count,
      ...?params,
    };

    return t(value, params: allParams);
  }

  /// Check if a key exists in current language pack
  bool hasKey(String key) {
    return _currentKeys.containsKey(key) || _fallbackKeys.containsKey(key);
  }

  /// Get all keys for a specific namespace
  Map<String, String> getNamespaceKeys(String namespace) {
    final Map<String, String> result = {};
    final prefix = '$namespace.';

    // Add from current language
    _currentKeys.forEach((key, value) {
      if (key.startsWith(prefix)) {
        result[key] = value;
      }
    });

    // Add from fallback if not present
    _fallbackKeys.forEach((key, value) {
      if (key.startsWith(prefix) && !result.containsKey(key)) {
        result[key] = value;
      }
    });

    return result;
  }

  /// Refresh language packs from server
  Future<void> refresh() async {
    await initialize();
  }

  /// Clear cached language packs
  Future<void> clearCache() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((key) =>
      key.startsWith(_cachePrefix) || key.startsWith(_versionPrefix)
    ).toList();

    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  // Private methods

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString(_languageKey) ?? 'en';
  }

  Future<void> _saveLanguagePreference(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  Future<void> _loadAvailableLanguages() async {
    try {
      final response = await DioClient.instance.get('/language-pack/available');

      if (response.statusCode == 200 && response.data['success']) {
        final List<dynamic> languagesData = response.data['data'];
        final newLanguages = languagesData
            .map((lang) => AvailableLanguage.fromJson(lang))
            .toList();

        // Only update if we got languages, otherwise keep defaults
        if (newLanguages.isNotEmpty) {
          _availableLanguages = newLanguages;
        }
      }
    } catch (e) {
      debugPrint('Failed to load available languages: $e');
      // Keep existing default languages if API fails, don't override
      if (_availableLanguages.isEmpty) {
        _availableLanguages = _getDefaultLanguages();
      }
    }
  }

  Future<void> _loadLanguagePack(String languageCode, {bool isFallback = false}) async {
    try {
      // Check if we need to update from server
      final needsUpdate = await _shouldUpdateLanguagePack(languageCode);

      Map<String, String> keys;

      if (needsUpdate) {
        // Load from server
        keys = await _loadLanguagePackFromServer(languageCode);
        await _cacheLanguagePack(languageCode, keys);
      } else {
        // Load from cache
        keys = await _loadLanguagePackFromCache(languageCode);
      }

      if (isFallback) {
        _fallbackKeys = keys;
      } else {
        _currentKeys = keys;
      }

    } catch (e) {
      debugPrint('Failed to load language pack for $languageCode: $e');

      // Try to load from cache as fallback
      try {
        final cachedKeys = await _loadLanguagePackFromCache(languageCode);
        if (isFallback) {
          _fallbackKeys = cachedKeys;
        } else {
          _currentKeys = cachedKeys;
        }
      } catch (cacheError) {
        debugPrint('Failed to load cached language pack: $cacheError');
        // Use default pack if all else fails
        if (!isFallback && languageCode == 'en') {
          _currentKeys = _getDefaultLanguagePack();
        }
      }
    }
  }

  Future<bool> _shouldUpdateLanguagePack(String languageCode) async {
    try {
      // Get server version
      final response = await DioClient.instance.get('/language-pack/pack/$languageCode/version');

      if (response.statusCode == 200 && response.data['success']) {
        final serverVersion = response.data['data']['version'];

        // Get cached version
        final prefs = await SharedPreferences.getInstance();
        final cachedVersion = prefs.getString('$_versionPrefix$languageCode');

        return cachedVersion != serverVersion;
      }
    } catch (e) {
      debugPrint('Failed to check version for $languageCode: $e');
    }

    // Default to not updating if we can't check
    return false;
  }

  Future<Map<String, String>> _loadLanguagePackFromServer(String languageCode) async {
    final response = await DioClient.instance.get('/language-pack/pack/$languageCode');

    if (response.statusCode == 200 && response.data['success']) {
      final packData = response.data['data'];
      final Map<String, String> keys = Map<String, String>.from(packData['keys']);

      // Cache the version
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_versionPrefix$languageCode', packData['version']);

      return keys;
    } else {
      throw Exception('Failed to load language pack from server');
    }
  }

  Future<void> _cacheLanguagePack(String languageCode, Map<String, String> keys) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_cachePrefix$languageCode', json.encode(keys));
  }

  Future<Map<String, String>> _loadLanguagePackFromCache(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('$_cachePrefix$languageCode');

    if (cached != null) {
      final Map<String, dynamic> decoded = json.decode(cached);
      return Map<String, String>.from(decoded);
    } else {
      throw Exception('No cached language pack found for $languageCode');
    }
  }

  Future<void> _loadDefaultLanguagePack() async {
    _currentKeys = _getDefaultLanguagePack();
    _fallbackKeys = _getDefaultLanguagePack();
  }

  Map<String, String> _getDefaultLanguagePack() {
    return {
      'common.loading': 'Loading...',
      'common.error': 'Error',
      'common.success': 'Success',
      'common.cancel': 'Cancel',
      'common.save': 'Save',
      'common.delete': 'Delete',
      'common.edit': 'Edit',
      'common.close': 'Close',
      'auth.login': 'Login',
      'auth.logout': 'Logout',
      'auth.register': 'Register',
      'auth.email': 'Email',
      'auth.password': 'Password',
      'auth.welcome_back': 'Welcome Back',
      'auth.sign_in_description': 'Sign in to your QuickUploader account',
      'auth.email_hint': 'Enter your email',
      'auth.password_hint': 'Enter your password',
      'auth.sign_in': 'Sign In',
      'auth.sign_up': 'Sign Up',
      'auth.no_account': 'Don\'t have an account? ',
      'auth.email_required': 'Email is required',
      'auth.email_invalid': 'Please enter a valid email',
      'auth.password_required': 'Password is required',
      'auth.password_min_length': 'Password must be at least 6 characters',
      'auth.remember_me': 'Remember me for 30 days',
      'files.upload': 'Upload',
      'files.download': 'Download',
      'files.delete': 'Delete File',
      'dashboard.title': 'Dashboard',
      'settings.title': 'Settings',
      'settings.language': 'Language',
      'language.current': 'Current Language',
      'language.select': 'Select Language',
      'language.change': 'Change Language',
      'language.changed': 'Language changed successfully',
      'language.changeError': 'Failed to change language',
    };
  }

  List<AvailableLanguage> _getDefaultLanguages() {
    return [
      AvailableLanguage(code: 'en', name: 'English', version: '1.0.0'),
      AvailableLanguage(code: 'es', name: 'Español', version: '1.0.0'),
      AvailableLanguage(code: 'fr', name: 'Français', version: '1.0.0'),
      AvailableLanguage(code: 'de', name: 'Deutsch', version: '1.0.0'),
      AvailableLanguage(code: 'id', name: 'Bahasa Indonesia', version: '1.0.0'),
    ];
  }
}

/// Available language model
class AvailableLanguage {
  final String code;
  final String name;
  final String version;
  final DateTime? lastUpdated;
  final int? completionPercentage;
  final bool? isDefault;

  AvailableLanguage({
    required this.code,
    required this.name,
    required this.version,
    this.lastUpdated,
    this.completionPercentage,
    this.isDefault,
  });

  factory AvailableLanguage.fromJson(Map<String, dynamic> json) {
    return AvailableLanguage(
      code: json['code'],
      name: json['name'],
      version: json['version'],
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : null,
      completionPercentage: json['completionPercentage'],
      isDefault: json['isDefault'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'version': version,
      'lastUpdated': lastUpdated?.toIso8601String(),
      'completionPercentage': completionPercentage,
      'isDefault': isDefault,
    };
  }
}

/// Extension for easy access to localization in widgets
extension LocalizationExtension on BuildContext {
  LocalizationService get l10n => LocalizationService.instance;

  String t(String key, {Map<String, dynamic>? params}) {
    return LocalizationService.instance.t(key, params: params);
  }

  String tp(String key, int count, {Map<String, dynamic>? params}) {
    return LocalizationService.instance.tp(key, count, params: params);
  }
}