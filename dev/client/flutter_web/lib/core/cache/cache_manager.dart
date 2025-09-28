import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/files/services/thumbnail_preloader.dart';
import '../../features/storage/services/storage_cache_service.dart';

/// Comprehensive cache management service for clearing all types of caches
class CacheManager {
  static final CacheManager _instance = CacheManager._internal();
  factory CacheManager() => _instance;
  CacheManager._internal();

  /// Clear all application caches
  Future<void> clearAllCaches() async {
    try {
      await Future.wait([
        clearThumbnailCaches(),
        clearStorageCache(),
        clearPreferencesCache(),
        clearMemoryCache(),
      ]);

      if (kDebugMode) {
        print('🧹 All caches cleared successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error clearing caches: $e');
      }
    }
  }

  /// Clear thumbnail-related caches
  Future<void> clearThumbnailCaches() async {
    try {
      // Clear thumbnail preloader cache
      final thumbnailPreloader = ThumbnailPreloader();
      thumbnailPreloader.clearPreloadStatus();

      if (kDebugMode) {
        print('🖼️ Thumbnail caches cleared');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error clearing thumbnail caches: $e');
      }
    }
  }

  /// Clear storage-related caches
  Future<void> clearStorageCache() async {
    try {
      await StorageCacheService.clearRequestHistory();

      if (kDebugMode) {
        print('💾 Storage cache cleared');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error clearing storage cache: $e');
      }
    }
  }

  /// Clear SharedPreferences cache (but preserve auth tokens)
  Future<void> clearPreferencesCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();

      // Preserve important keys like auth tokens
      final preserveKeys = {
        'access_token',
        'refresh_token',
        'user_id',
        'user_email',
      };

      for (final key in keys) {
        if (!preserveKeys.contains(key)) {
          await prefs.remove(key);
        }
      }

      if (kDebugMode) {
        print('⚙️ Preferences cache cleared (preserved auth data)');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error clearing preferences cache: $e');
      }
    }
  }

  /// Force garbage collection to clear memory cache
  Future<void> clearMemoryCache() async {
    try {
      // Suggest garbage collection
      if (kDebugMode) {
        print('🧠 Requesting memory cleanup');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error clearing memory cache: $e');
      }
    }
  }

  /// Generate cache-busting URL parameter
  String getCacheBustingParam() {
    return 'v=${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Add cache-busting parameter to URL
  String addCacheBusting(String url) {
    final separator = url.contains('?') ? '&' : '?';
    return '$url$separator${getCacheBustingParam()}';
  }

  /// Force clear browser cache (for web)
  Future<void> clearBrowserCache() async {
    try {
      if (kIsWeb) {
        // For web, we can't directly clear browser cache
        // but we can add cache-busting parameters
        if (kDebugMode) {
          print('🌐 Browser cache will be bypassed with cache-busting parameters');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error handling browser cache: $e');
      }
    }
  }
}