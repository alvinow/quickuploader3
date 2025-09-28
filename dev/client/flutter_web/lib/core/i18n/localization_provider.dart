import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'localization_service.dart';

class LocalizationProvider extends ChangeNotifier {
  final LocalizationService _localizationService = LocalizationService.instance;

  String get currentLanguage => _localizationService.currentLanguage;
  bool get isLoading => _localizationService.isLoading;
  String? get error => _localizationService.error;
  List<AvailableLanguage> get availableLanguages => _localizationService.availableLanguages;

  LocalizationProvider() {
    _localizationService.addListener(_onLocalizationChanged);
    _initializeIfNeeded();
  }

  @override
  void dispose() {
    _localizationService.removeListener(_onLocalizationChanged);
    super.dispose();
  }

  void _onLocalizationChanged() {
    debugPrint('🔔 LocalizationProvider: Received notification from LocalizationService');
    debugPrint('📊 LocalizationProvider: Current language: ${_localizationService.currentLanguage}');
    debugPrint('🔍 LocalizationProvider: Testing direct t() call for "auth.email": ${_localizationService.t("auth.email")}');
    debugPrint('🔔 LocalizationProvider: Notifying UI consumers');
    notifyListeners();
    debugPrint('✅ LocalizationProvider: notifyListeners() completed');
  }

  Future<void> _initializeIfNeeded() async {
    if (!_localizationService.isLoading && _localizationService.availableLanguages.isEmpty) {
      await initialize();
    }
  }

  /// Initialize the localization system
  Future<void> initialize() async {
    await _localizationService.initialize();
  }

  /// Change the current language
  Future<bool> changeLanguage(String languageCode) async {
    return await _localizationService.changeLanguage(languageCode);
  }

  /// Get localized string by key
  String t(String key, {Map<String, dynamic>? params}) {
    return _localizationService.t(key, params: params);
  }

  /// Get localized string with plural support
  String tp(String key, int count, {Map<String, dynamic>? params}) {
    return _localizationService.tp(key, count, params: params);
  }

  /// Check if a key exists in current language pack
  bool hasKey(String key) {
    return _localizationService.hasKey(key);
  }

  /// Get all keys for a specific namespace
  Map<String, String> getNamespaceKeys(String namespace) {
    return _localizationService.getNamespaceKeys(namespace);
  }

  /// Refresh language packs from server
  Future<void> refresh() async {
    await _localizationService.refresh();
  }

  /// Clear cached language packs
  Future<void> clearCache() async {
    await _localizationService.clearCache();
  }

  /// Get language name for display
  String getLanguageName(String languageCode) {
    final language = availableLanguages.firstWhere(
      (lang) => lang.code == languageCode,
      orElse: () => AvailableLanguage(
        code: languageCode,
        name: languageCode.toUpperCase(),
        version: '1.0.0',
      ),
    );
    return language.name;
  }

  /// Check if language is available
  bool isLanguageAvailable(String languageCode) {
    return availableLanguages.any((lang) => lang.code == languageCode);
  }

  /// Get language by code
  AvailableLanguage? getLanguage(String languageCode) {
    try {
      return availableLanguages.firstWhere((lang) => lang.code == languageCode);
    } catch (e) {
      return null;
    }
  }
}

/// Widget to provide localization context to the app
class LocalizationWrapper extends StatelessWidget {
  final Widget child;
  final LocalizationProvider? localizationProvider;

  const LocalizationWrapper({
    Key? key,
    required this.child,
    this.localizationProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<LocalizationProvider>(
      create: (context) => localizationProvider ?? LocalizationProvider(),
      child: child,
    );
  }
}

/// Consumer widget for localization
class LocalizationConsumer extends StatelessWidget {
  final Widget Function(BuildContext context, LocalizationProvider localization, Widget? child) builder;
  final Widget? child;

  const LocalizationConsumer({
    Key? key,
    required this.builder,
    this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationProvider>(
      builder: builder,
      child: child,
    );
  }
}