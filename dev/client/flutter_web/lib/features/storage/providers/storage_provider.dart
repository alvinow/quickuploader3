import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../models/storage_model.dart';
import '../services/storage_service.dart';
import '../services/storage_cache_service.dart';
import '../../../core/network/dio_client.dart';
import '../../auth/providers/auth_provider.dart';

class StorageProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService(DioClient.instance);
  
  StorageInfo? _storageInfo;
  bool _isLoading = false;
  String? _error;
  DateTime? _lastUpdated;
  
  StorageProvider() {
    if (kDebugMode) {
      print('StorageProvider: Constructor called');
    }
    // Trigger API call after a small delay
    Future.delayed(Duration(milliseconds: 100), () {
      _makeDirectApiCall();
    });
  }

  StorageInfo? get storageInfo => _storageInfo;
  bool get isLoading => _isLoading;
  String? get error => _error;
  DateTime? get lastUpdated => _lastUpdated;
  
  bool get hasStorageInfo => _storageInfo != null;
  bool get isNearLimit => _storageInfo?.isNearLimit ?? false;
  bool get isAtLimit => _storageInfo?.isAtLimit ?? false;
  
  double get usagePercentage => _storageInfo?.usagePercentage ?? 0.0;
  String get formattedUsed => _storageInfo?.formattedUsed ?? '0 B';
  String get formattedLimit => _storageInfo?.formattedLimit ?? '10 GB';
  String get formattedAvailable => _storageInfo?.formattedAvailable ?? '10 GB';

  StorageWarningLevel get warningLevel => 
      _storageService.getWarningLevel(usagePercentage);

  /// Private initialization method called in constructor
  void _initialize() {
    // Schedule initialization for next frame to avoid calling during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _makeDirectApiCall();
    });
  }

  /// Make a direct API call for testing (no rate limiting)
  Future<void> _makeDirectApiCall() async {
    // Skip auto-initialization for now to avoid errors
    // Just set a neutral state
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  /// Initialize storage info (always loads on first call)
  Future<void> initialize() async {
    if (kDebugMode) {
      print('StorageProvider: initialize() called');
    }
    
    try {
      // For debugging - bypass cache completely and make direct API call
      if (kDebugMode) {
        print('StorageProvider: Making direct API call for debugging');
      }
      
      _isLoading = true;
      _error = null;
      notifyListeners();
      
      final storageInfo = await _storageService.getStorageInfo();
      if (storageInfo != null) {
        if (kDebugMode) {
          print('StorageProvider: Successfully received storage info in initialize');
        }
        _storageInfo = storageInfo;
        _lastUpdated = DateTime.now();
        _error = null;
      } else {
        if (kDebugMode) {
          print('StorageProvider: API returned null storage info in initialize');
        }
        _error = 'Failed to load storage information';
      }
    } catch (e) {
      if (kDebugMode) {
        print('StorageProvider: Exception in initialize: $e');
      }
      _error = 'Error loading storage: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load storage information from the server (with rate limiting)
  Future<void> loadStorageInfo() async {
    if (_isLoading) return;
    
    // Check if we can make a request (1-minute rate limiting)
    final canRequest = await StorageCacheService.canMakeRequest();
    if (!canRequest) {
      return; // Too soon, respect rate limit
    }
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Mark that we're making a request
      await StorageCacheService.markRequestMade();
      
      final storageInfo = await _storageService.getStorageInfo();
      if (storageInfo != null) {
        _storageInfo = storageInfo;
        _lastUpdated = DateTime.now();
        _error = null;
      } else {
        _error = 'Failed to load storage information';
      }
    } catch (e) {
      _error = 'Error loading storage: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Force load storage information from the server (no rate limiting for testing)
  Future<void> forceLoadStorageInfo() async {
    if (_isLoading) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('StorageProvider: Starting storage API call...');
      
      // Direct API call without any SharedPreferences or caching
      final storageInfo = await _storageService.getStorageInfo();
      
      print('StorageProvider: API call completed');
      
      if (storageInfo != null) {
        print('StorageProvider: Received storage info successfully');
        _storageInfo = storageInfo;
        _lastUpdated = DateTime.now();
        _error = null;
      } else {
        print('StorageProvider: API returned null');
        _error = 'API returned null - check authentication';
      }
    } catch (e) {
      print('StorageProvider: Exception caught: $e');
      _error = 'API Error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Recalculate storage usage (forces fresh data)
  Future<void> recalculateStorage() async {
    if (_isLoading) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Clear rate limit for recalculation
      await StorageCacheService.clearRequestHistory();
      await StorageCacheService.markRequestMade();
      
      final storageInfo = await _storageService.recalculateStorage();
      if (storageInfo != null) {
        _storageInfo = storageInfo;
        _lastUpdated = DateTime.now();
        _error = null;
      } else {
        _error = 'Failed to recalculate storage';
      }
    } catch (e) {
      _error = 'Error recalculating storage: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Check if a file can be uploaded
  bool canUploadFile(int fileSize) {
    if (_storageInfo == null) return false;
    return _storageService.canUploadFile(_storageInfo!, fileSize);
  }

  /// Get upload validation message
  String? getUploadValidationMessage(int fileSize) {
    if (_storageInfo == null) {
      return 'Storage information not available';
    }

    if (!canUploadFile(fileSize)) {
      final formattedFileSize = _storageService.formatBytes(fileSize);
      return 'Insufficient storage space. Required: $formattedFileSize, Available: ${_storageInfo!.formattedAvailable}';
    }

    return null;
  }

  /// Update storage after successful upload
  void updateStorageAfterUpload(int fileSize) {
    if (_storageInfo != null) {
      final newUsed = _storageInfo!.storageUsed + fileSize;
      final newAvailable = _storageInfo!.storageLimit - newUsed;
      final newPercentage = (newUsed / _storageInfo!.storageLimit) * 100;

      _storageInfo = StorageInfo(
        storageUsed: newUsed,
        storageLimit: _storageInfo!.storageLimit,
        storageAvailable: newAvailable,
        usagePercentage: newPercentage,
        formattedUsed: _storageService.formatBytes(newUsed),
        formattedLimit: _storageInfo!.formattedLimit,
        formattedAvailable: _storageService.formatBytes(newAvailable),
      );
      
      _lastUpdated = DateTime.now();
      notifyListeners();
    }
  }

  /// Update storage after file deletion
  void updateStorageAfterDeletion(int fileSize) {
    if (_storageInfo != null) {
      final newUsed = (_storageInfo!.storageUsed - fileSize).clamp(0, _storageInfo!.storageLimit);
      final newAvailable = _storageInfo!.storageLimit - newUsed;
      final newPercentage = (newUsed / _storageInfo!.storageLimit) * 100;

      _storageInfo = StorageInfo(
        storageUsed: newUsed,
        storageLimit: _storageInfo!.storageLimit,
        storageAvailable: newAvailable,
        usagePercentage: newPercentage,
        formattedUsed: _storageService.formatBytes(newUsed),
        formattedLimit: _storageInfo!.formattedLimit,
        formattedAvailable: _storageService.formatBytes(newAvailable),
      );
      
      _lastUpdated = DateTime.now();
      notifyListeners();
    }
  }

  /// Clear storage info
  void clear() {
    _storageInfo = null;
    _error = null;
    _lastUpdated = null;
    notifyListeners();
  }
}