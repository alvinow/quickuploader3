import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/dio_client.dart';
import '../models/storage_model.dart';

class StorageService {
  final DioClient _dioClient;

  StorageService(this._dioClient);

  /// Get current user's storage information
  Future<StorageInfo?> getStorageInfo() async {
    try {
      if (kDebugMode) {
        print('StorageService: Making GET request to /storage/info');
      }
      
      final response = await _dioClient.get('/storage/info');

      if (response.statusCode == 200 && response.data != null) {
        if (kDebugMode) {
          print('StorageService: Received successful response');
        }
        return StorageInfo.fromJson(response.data);
      }
      
      if (kDebugMode) {
        print('StorageService: Response status: ${response.statusCode}');
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('StorageService: Exception in getStorageInfo: $e');
      }
      // Error getting storage info
      return null;
    }
  }

  /// Recalculate user's storage usage
  Future<StorageInfo?> recalculateStorage() async {
    try {
      final response = await _dioClient.get('/storage/recalculate');

      if (response.statusCode == 200 && response.data != null) {
        return StorageInfo.fromJson(response.data);
      }
      return null;
    } catch (e) {
      // Error recalculating storage
      return null;
    }
  }

  /// Get storage statistics (admin only)
  Future<StorageStatistics?> getStorageStatistics() async {
    try {
      final response = await _dioClient.get('/storage/statistics');

      if (response.statusCode == 200 && response.data != null) {
        return StorageStatistics.fromJson(response.data);
      }
      return null;
    } catch (e) {
      // Error getting storage statistics
      return null;
    }
  }

  /// Check if user has enough space for a file
  bool canUploadFile(StorageInfo storageInfo, int fileSize) {
    return storageInfo.storageAvailable >= fileSize;
  }

  /// Get storage warning color based on usage percentage
  StorageWarningLevel getWarningLevel(double usagePercentage) {
    if (usagePercentage >= 95.0) {
      return StorageWarningLevel.critical;
    } else if (usagePercentage >= 80.0) {
      return StorageWarningLevel.warning;
    } else if (usagePercentage >= 60.0) {
      return StorageWarningLevel.moderate;
    }
    return StorageWarningLevel.normal;
  }

  /// Format bytes to human readable format
  String formatBytes(int bytes) {
    if (bytes == 0) return '0 B';

    const List<String> sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
    final int i = (bytes == 0) ? 0 : (bytes.bitLength - 1) ~/ 10;
    final double size = bytes / (1 << (i * 10));

    return '${size.toStringAsFixed(i == 0 ? 0 : 1)} ${sizes[i]}';
  }
}

enum StorageWarningLevel {
  normal,
  moderate,
  warning,
  critical,
}