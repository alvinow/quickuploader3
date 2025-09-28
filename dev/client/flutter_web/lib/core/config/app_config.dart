import 'dart:convert';
import 'package:flutter/services.dart';

class AppConfig {
  static AppConfig? _instance;
  static AppConfig get instance => _instance!;
  
  late final Map<String, dynamic> _config;

  // App Configuration
  String get appName => _config['app']['name'];
  String get appVersion => _config['app']['version'];
  String get environment => _config['app']['environment'];

  // API Configuration
  String get baseUrl => _config['api']['baseUrl'];
  Duration get connectTimeout => Duration(milliseconds: _config['api']['timeout']['connect']);
  Duration get receiveTimeout => Duration(milliseconds: _config['api']['timeout']['receive']);
  Duration get sendTimeout => Duration(milliseconds: _config['api']['timeout']['send']);
  int get maxRetryAttempts => _config['api']['retries']['maxAttempts'];
  int get retryBackoffDelay => _config['api']['retries']['backoffDelay'];

  // Upload Configuration
  int get maxFileSize => _config['upload']['maxFileSize'];
  int get maxFileSizeMB => _config['upload']['maxFileSizeMB'];
  List<String> get allowedFileTypes => List<String>.from(_config['upload']['allowedFileTypes']);
  List<String> get allowedExtensions => List<String>.from(_config['upload']['allowedExtensions']);
  int get chunkSize => _config['upload']['chunkSize'];
  int get chunkSizeMB => _config['upload']['chunkSizeMB'];
  bool get enableChunkedUpload => _config['upload']['enableChunkedUpload'];
  bool get enableProgressTracking => _config['upload']['enableProgressTracking'];
  bool get enableRetry => _config['upload']['enableRetry'];
  int get maxUploadRetryAttempts => _config['upload']['maxRetryAttempts'];

  // Type-specific upload limits
  int get imageMaxFileSize => _config['upload']['typeLimits']['image']['maxFileSize'];
  int get imageMaxFileSizeMB => _config['upload']['typeLimits']['image']['maxFileSizeMB'];
  int get documentMaxFileSize => _config['upload']['typeLimits']['document']['maxFileSize'];
  int get documentMaxFileSizeMB => _config['upload']['typeLimits']['document']['maxFileSizeMB'];
  int get videoMaxFileSize => _config['upload']['typeLimits']['video']['maxFileSize'];
  int get videoMaxFileSizeMB => _config['upload']['typeLimits']['video']['maxFileSizeMB'];
  int get defaultMaxFileSize => _config['upload']['typeLimits']['default']['maxFileSize'];
  int get defaultMaxFileSizeMB => _config['upload']['typeLimits']['default']['maxFileSizeMB'];

  // Download Configuration
  bool get enableStreaming => _config['download']['enableStreaming'];
  bool get enableRangeRequests => _config['download']['enableRangeRequests'];
  Duration get downloadTimeout => Duration(milliseconds: _config['download']['downloadTimeout']);

  // UI Configuration
  String get primaryColor => _config['ui']['theme']['primaryColor'];
  bool get enableDarkMode => _config['ui']['theme']['enableDarkMode'];
  String get defaultTheme => _config['ui']['theme']['defaultTheme'];
  
  // Responsive Breakpoints
  int get mobileBreakpoint => _config['ui']['responsive']['mobileBreakpoint'];
  int get tabletBreakpoint => _config['ui']['responsive']['tabletBreakpoint'];
  int get desktopBreakpoint => _config['ui']['responsive']['desktopBreakpoint'];

  // Upload UI
  bool get showProgressPercentage => _config['ui']['upload']['showProgressPercentage'];
  bool get showUploadSpeed => _config['ui']['upload']['showUploadSpeed'];
  bool get showFilePreview => _config['ui']['upload']['showFilePreview'];
  bool get enableDragAndDrop => _config['ui']['upload']['enableDragAndDrop'];
  double get uploadZoneHeight => _config['ui']['upload']['uploadZoneHeight'].toDouble();

  // File List UI
  int get itemsPerPage => _config['ui']['fileList']['itemsPerPage'];
  bool get enableSearch => _config['ui']['fileList']['enableSearch'];
  bool get enableSorting => _config['ui']['fileList']['enableSorting'];
  bool get enableFiltering => _config['ui']['fileList']['enableFiltering'];
  bool get showFileIcons => _config['ui']['fileList']['showFileIcons'];
  bool get showFileSize => _config['ui']['fileList']['showFileSize'];
  bool get showUploadDate => _config['ui']['fileList']['showUploadDate'];

  // Security Configuration
  bool get enableCSRFProtection => _config['security']['enableCSRFProtection'];
  Duration get tokenRefreshThreshold => Duration(milliseconds: _config['security']['tokenRefreshThreshold']);
  Duration get sessionTimeout => Duration(milliseconds: _config['security']['sessionTimeout']);
  bool get enableSecureStorage => _config['security']['enableSecureStorage'];

  // Feature Flags
  bool get enableFileSharing => _config['features']['enableFileSharing'];
  bool get enableFileVersioning => _config['features']['enableFileVersioning'];
  bool get enableFileComments => _config['features']['enableFileComments'];
  bool get enableBulkOperations => _config['features']['enableBulkOperations'];
  bool get enableFilePreview => _config['features']['enableFilePreview'];
  bool get enableMetadataEditing => _config['features']['enableMetadataEditing'];

  // Analytics Configuration
  bool get enableUsageTracking => _config['analytics']['enableUsageTracking'];
  bool get enablePerformanceMonitoring => _config['analytics']['enablePerformanceMonitoring'];
  bool get enableErrorReporting => _config['analytics']['enableErrorReporting'];

  // Development Configuration
  int get webServerPort => _config['development']['webServerPort'];
  int get mobileAppPort => _config['development']['mobileAppPort'];
  bool get debugMode => _config['development']['debugMode'];
  bool get hotReload => _config['development']['hotReload'];

  // Cache Configuration
  bool get enableFileListCache => _config['cache']['enableFileListCache'];
  Duration get cacheExpiration => Duration(milliseconds: _config['cache']['cacheExpiration']);
  int get maxCacheSize => _config['cache']['maxCacheSize'];

  // Initialize configuration from JSON file
  static Future<void> initialize({String? environment}) async {
    // Determine the environment if not provided
    environment ??= const String.fromEnvironment('ENVIRONMENT', defaultValue: 'development');

    // Load environment-specific config
    String configPath = 'assets/config/app_config.$environment.json';

    // Try to load environment-specific config, fallback to default if not found
    String configString;
    try {
      configString = await rootBundle.loadString(configPath);
    } catch (e) {
      // Fallback to default config
      configString = await rootBundle.loadString('assets/config/app_config.json');
    }

    final configJson = json.decode(configString);

    // Process environment variable substitution for production
    if (environment == 'production') {
      _processEnvironmentVariables(configJson);
    }

    _instance = AppConfig._internal(configJson);
  }

  // Process environment variable substitution
  static void _processEnvironmentVariables(Map<String, dynamic> config) {
    void processNode(dynamic node) {
      if (node is Map<String, dynamic>) {
        node.forEach((key, value) {
          if (value is String && value.startsWith('\${') && value.endsWith('}')) {
            // Extract environment variable name
            final envVar = value.substring(2, value.length - 1);

            // Handle specific environment variables
            String? envValue;
            switch (envVar) {
              case 'API_BASE_URL':
                envValue = const String.fromEnvironment('API_BASE_URL');
                break;
              // Add more environment variables as needed
            }

            // Use current URL if API_BASE_URL is not provided
            if (envVar == 'API_BASE_URL' && (envValue == null || envValue.isEmpty)) {
              // Try to determine the current origin
              final currentOrigin = Uri.base.origin;
              node[key] = '$currentOrigin/api';
            } else if (envValue != null && envValue.isNotEmpty) {
              node[key] = envValue;
            } else {
              // Keep the placeholder if no env var is set (for debugging)
              node[key] = value;
            }
          } else if (value is Map<String, dynamic> || value is List) {
            processNode(value);
          }
        });
      } else if (node is List) {
        for (var item in node) {
          processNode(item);
        }
      }
    }

    processNode(config);
  }

  AppConfig._internal(this._config);

  // Helper methods
  bool isFileTypeAllowed(String mimeType) {
    return allowedFileTypes.contains(mimeType.toLowerCase());
  }

  bool isExtensionAllowed(String extension) {
    return allowedExtensions.contains(extension.toLowerCase().replaceAll('.', ''));
  }

  String getFormattedFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  bool isFileSizeValid(int bytes) {
    return bytes <= maxFileSize;
  }

  bool isFileSizeValidForType(int bytes, String mimeType) {
    final maxSize = getMaxFileSizeForType(mimeType);
    return bytes <= maxSize;
  }

  int getMaxFileSizeForType(String mimeType) {
    if (mimeType.startsWith('image/')) {
      return imageMaxFileSize;
    } else if (mimeType.startsWith('video/')) {
      return videoMaxFileSize;
    } else if (mimeType == 'application/pdf' || 
               mimeType.startsWith('text/') ||
               mimeType == 'application/msword' ||
               mimeType == 'application/vnd.openxmlformats-officedocument.wordprocessingml.document' ||
               mimeType == 'application/vnd.ms-excel' ||
               mimeType == 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet') {
      return documentMaxFileSize;
    } else {
      return defaultMaxFileSize;
    }
  }

  String getFileTypeCategory(String mimeType) {
    if (mimeType.startsWith('image/')) {
      return 'image';
    } else if (mimeType.startsWith('video/')) {
      return 'video';
    } else if (mimeType == 'application/pdf' || 
               mimeType.startsWith('text/') ||
               mimeType == 'application/msword' ||
               mimeType == 'application/vnd.openxmlformats-officedocument.wordprocessingml.document' ||
               mimeType == 'application/vnd.ms-excel' ||
               mimeType == 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet') {
      return 'document';
    } else {
      return 'other';
    }
  }

  String getMaxFileSizeFormatted() {
    return getFormattedFileSize(maxFileSize);
  }

  String getMaxFileSizeFormattedForType(String mimeType) {
    return getFormattedFileSize(getMaxFileSizeForType(mimeType));
  }

  List<String> getAllowedExtensionsForDisplay() {
    return allowedExtensions.map((ext) => ext.toUpperCase()).toList();
  }

  // Environment helpers
  bool get isDevelopment => environment == 'development';
  bool get isProduction => environment == 'production';
  bool get isStaging => environment == 'staging';

  // Debug information
  Map<String, dynamic> getDebugInfo() {
    return {
      'appName': appName,
      'version': appVersion,
      'environment': environment,
      'baseUrl': baseUrl,
      'maxFileSize': getFormattedFileSize(maxFileSize),
      'allowedTypes': allowedFileTypes.length,
      'allowedExtensions': allowedExtensions.length,
    };
  }
}