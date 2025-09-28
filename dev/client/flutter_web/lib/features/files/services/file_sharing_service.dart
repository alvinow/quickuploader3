import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/app_constants.dart';

class FileSharingService {
  final DioClient _dioClient = DioClient.instance;

  /// Update file visibility (public/private)
  Future<Map<String, dynamic>?> updateFileVisibility({
    required String fileId,
    required String visibility,
  }) async {
    try {
      final response = await _dioClient.dio.put(
        '${AppConstants.baseUrl}/sharing/files/$fileId/visibility',
        data: {
          'visibility': visibility,
        },
      );

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error updating file visibility: $e');
    }
  }

  /// Get file permissions
  Future<List<Map<String, dynamic>>> getFilePermissions(String fileId) async {
    try {
      final response = await _dioClient.dio.get(
        '${AppConstants.baseUrl}/sharing/files/$fileId/permissions',
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error fetching file permissions: $e');
    }
  }

  /// Share file with specific user
  Future<Map<String, dynamic>?> shareFileWithUser({
    required String fileId,
    required String userEmail,
    required String accessLevel,
    DateTime? expiresAt,
  }) async {
    try {
      final data = {
        'userEmail': userEmail,
        'accessLevel': accessLevel,
      };

      if (expiresAt != null) {
        data['expiresAt'] = expiresAt.toIso8601String();
      }

      final response = await _dioClient.dio.post(
        '${AppConstants.baseUrl}/sharing/files/$fileId/share',
        data: data,
      );

      if (response.statusCode == 201) {
        return response.data;
      }
      return null;
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error sharing file: $e');
    }
  }

  /// Bulk share file with multiple users
  Future<Map<String, dynamic>?> bulkShareFile({
    required String fileId,
    required List<Map<String, dynamic>> shares,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        '${AppConstants.baseUrl}/sharing/files/$fileId/share/bulk',
        data: {
          'shares': shares,
        },
      );

      if (response.statusCode == 201) {
        return response.data;
      }
      return null;
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error bulk sharing file: $e');
    }
  }

  /// Update user permission for file
  Future<Map<String, dynamic>?> updatePermission({
    required String fileId,
    required String userId,
    required String accessLevel,
    DateTime? expiresAt,
  }) async {
    try {
      final data = {
        'accessLevel': accessLevel,
      };

      if (expiresAt != null) {
        data['expiresAt'] = expiresAt.toIso8601String();
      }

      final response = await _dioClient.dio.put(
        '${AppConstants.baseUrl}/sharing/files/$fileId/permissions/$userId',
        data: data,
      );

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error updating permission: $e');
    }
  }

  /// Revoke user permission for file
  Future<bool> revokePermission({
    required String fileId,
    required String userId,
  }) async {
    try {
      final response = await _dioClient.dio.delete(
        '${AppConstants.baseUrl}/sharing/files/$fileId/permissions/$userId',
      );

      return response.statusCode == 204;
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error revoking permission: $e');
    }
  }

  /// Get file access logs
  Future<Map<String, dynamic>> getFileAccessLogs({
    required String fileId,
    String? action,
    String? userId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int limit = 50,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (action != null) queryParams['action'] = action;
      if (userId != null) queryParams['userId'] = userId;
      if (startDate != null) queryParams['startDate'] = startDate.toIso8601String();
      if (endDate != null) queryParams['endDate'] = endDate.toIso8601String();

      final response = await _dioClient.dio.get(
        '${AppConstants.baseUrl}/sharing/files/$fileId/access-logs',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        return response.data;
      }
      return {'logs': [], 'pagination': {}};
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error fetching access logs: $e');
    }
  }

  /// Get user's file permissions (files shared with current user)
  Future<List<Map<String, dynamic>>> getUserFilePermissions() async {
    try {
      final response = await _dioClient.dio.get(
        '${AppConstants.baseUrl}/sharing/my-permissions',
      );

      if (response.statusCode == 200) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error fetching user permissions: $e');
    }
  }

  /// Get public file info (no authentication required)
  Future<Map<String, dynamic>?> getPublicFileInfo(String shareToken) async {
    try {
      // For public files, we'll use a direct Dio instance without auth interceptors
      final publicDio = Dio();
      final response = await publicDio.get(
        '${AppConstants.baseUrl}/public/share/$shareToken',
      );

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw Exception('Unexpected error fetching public file info: $e');
    }
  }

  /// Generate public file URLs
  String getPublicFileViewUrl(String shareToken) {
    final baseUrl = AppConstants.baseUrl.replaceAll('/api', '');
    return '$baseUrl/api/public/share/$shareToken/view';
  }

  String getPublicFileDownloadUrl(String shareToken) {
    final baseUrl = AppConstants.baseUrl.replaceAll('/api', '');
    return '$baseUrl/api/public/share/$shareToken/download';
  }

  String getPublicFileStreamUrl(String shareToken) {
    final baseUrl = AppConstants.baseUrl.replaceAll('/api', '');
    return '$baseUrl/api/public/share/$shareToken/stream';
  }

  String getPublicFileInfoUrl(String shareToken) {
    final baseUrl = AppConstants.baseUrl.replaceAll('/api', '');
    return '$baseUrl/public/share/$shareToken';
  }

  /// Handle Dio exceptions and convert to meaningful error messages
  String _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet connection.';
      case DioExceptionType.sendTimeout:
        return 'Request timeout. Please try again.';
      case DioExceptionType.receiveTimeout:
        return 'Server response timeout. Please try again.';
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data?['message'] ?? 'Server error occurred';
        
        switch (statusCode) {
          case 400:
            return 'Bad request: $message';
          case 401:
            return 'Authentication required. Please log in again.';
          case 403:
            return 'Permission denied: $message';
          case 404:
            return 'File not found or no longer available';
          case 409:
            return 'Conflict: $message';
          case 500:
            return 'Server error. Please try again later.';
          default:
            return message;
        }
      case DioExceptionType.cancel:
        return 'Request was cancelled';
      case DioExceptionType.connectionError:
        return 'Connection error. Please check your internet connection.';
      default:
        return 'Network error occurred. Please try again.';
    }
  }
}