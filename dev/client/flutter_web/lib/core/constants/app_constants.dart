import '../config/app_config.dart';

class AppConstants {
  // Static getters that use AppConfig
  static String get appName => AppConfig.instance.appName;
  static String get baseUrl => AppConfig.instance.baseUrl;
  
  // API Endpoints (these remain static as they're relative paths)
  static const String authEndpoint = '/auth';
  static const String uploadEndpoint = '/upload';
  static const String downloadEndpoint = '/download';
  
  // Dynamic configuration from AppConfig
  static int get maxFileSize => AppConfig.instance.maxFileSize;
  static List<String> get allowedFileTypes => AppConfig.instance.allowedFileTypes;
  static List<String> get allowedExtensions => AppConfig.instance.allowedExtensions;
  
  static Duration get requestTimeout => AppConfig.instance.connectTimeout;
  static Duration get uploadTimeout => AppConfig.instance.sendTimeout;
  static Duration get downloadTimeout => AppConfig.instance.downloadTimeout;
  
  // These remain static as they're storage keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';

  // Helper methods using AppConfig
  static bool isFileTypeAllowed(String mimeType) {
    return AppConfig.instance.isFileTypeAllowed(mimeType);
  }

  static bool isExtensionAllowed(String extension) {
    return AppConfig.instance.isExtensionAllowed(extension);
  }

  static bool isFileSizeValid(int bytes) {
    return AppConfig.instance.isFileSizeValid(bytes);
  }

  static bool isFileSizeValidForType(int bytes, String mimeType) {
    return AppConfig.instance.isFileSizeValidForType(bytes, mimeType);
  }

  static int getMaxFileSizeForType(String mimeType) {
    return AppConfig.instance.getMaxFileSizeForType(mimeType);
  }

  static String getMaxFileSizeFormattedForType(String mimeType) {
    return AppConfig.instance.getMaxFileSizeFormattedForType(mimeType);
  }

  static String getFileTypeCategory(String mimeType) {
    return AppConfig.instance.getFileTypeCategory(mimeType);
  }

  static String getFormattedFileSize(int bytes) {
    return AppConfig.instance.getFormattedFileSize(bytes);
  }

  static String getMaxFileSizeFormatted() {
    return AppConfig.instance.getMaxFileSizeFormatted();
  }

  static List<String> getAllowedExtensionsForDisplay() {
    return AppConfig.instance.getAllowedExtensionsForDisplay();
  }
}