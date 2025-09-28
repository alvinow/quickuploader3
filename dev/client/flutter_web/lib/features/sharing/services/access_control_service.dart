import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../models/access_control_model.dart';

class AccessControlService {
  final DioClient _dioClient;

  AccessControlService(this._dioClient);

  // File Visibility Management
  Future<FileVisibilityInfo> getFileVisibility(String fileId) async {
    try {
      final response = await _dioClient.get('/upload/$fileId/visibility');
      return FileVisibilityInfo.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to get file visibility: $e');
    }
  }

  Future<FileVisibilityInfo> updateFileVisibility(
    String fileId,
    UpdateVisibilityRequest request,
  ) async {
    try {
      final response = await _dioClient.patch(
        '/upload/$fileId/visibility',
        data: request.toJson(),
      );
      return FileVisibilityInfo.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update file visibility: $e');
    }
  }

  // Permission Management
  Future<FilePermission> shareFileWithUser(
    String fileId,
    ShareFileRequest request,
  ) async {
    try {
      final response = await _dioClient.post(
        '/sharing/files/$fileId/share',
        data: request.toJson(),
      );
      return FilePermission.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to share file: $e');
    }
  }

  Future<Map<String, dynamic>> bulkShareFile(
    String fileId,
    BulkShareRequest request,
  ) async {
    try {
      final response = await _dioClient.post(
        '/sharing/files/$fileId/share/bulk',
        data: request.toJson(),
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to bulk share file: $e');
    }
  }

  Future<FilePermission> updatePermission(
    String fileId,
    String userId,
    AccessLevel accessLevel, {
    DateTime? expiresAt,
  }) async {
    try {
      final response = await _dioClient.put(
        '/sharing/files/$fileId/permissions/$userId',
        data: {
          'accessLevel': accessLevel.name,
          if (expiresAt != null) 'expiresAt': expiresAt.toIso8601String(),
        },
      );
      return FilePermission.fromJson(response.data);
    } catch (e) {
      throw Exception('Failed to update permission: $e');
    }
  }

  Future<void> revokePermission(String fileId, String userId) async {
    try {
      await _dioClient.delete('/sharing/files/$fileId/permissions/$userId');
    } catch (e) {
      throw Exception('Failed to revoke permission: $e');
    }
  }

  Future<List<FilePermission>> getFilePermissions(String fileId) async {
    try {
      final response = await _dioClient.get('/sharing/files/$fileId/permissions');
      final List<dynamic> data = response.data;
      return data.map((json) => FilePermission.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to get file permissions: $e');
    }
  }

  // Shared With Me - Get files shared with current user
  Future<List<SharedFile>> getSharedWithMeFiles() async {
    try {
      final response = await _dioClient.get('/sharing/my-permissions');
      final List<dynamic> data = response.data;
      
      // Transform the permission data to SharedFile format
      return data.map((permission) {
        final fileData = permission['fileId']; // Populated file data
        return SharedFile(
          id: fileData['_id'],
          originalName: fileData['originalName'],
          fileName: fileData['fileName'],
          mimeType: fileData['mimeType'],
          size: fileData['size'],
          uploadedAt: DateTime.parse(fileData['createdAt']),
          accessLevel: AccessLevel.values.firstWhere(
            (level) => level.name == permission['accessLevel'],
            orElse: () => AccessLevel.view,
          ),
          sharedBy: permission['grantedBy']['email'],
          sharedAt: DateTime.parse(permission['grantedAt']),
          isStarred: fileData['isStarred'] ?? false,
          isTrashed: fileData['isTrashed'] ?? false,
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to get shared files: $e');
    }
  }

  // Public File Access
  Future<Map<String, dynamic>> getPublicFileInfo(String shareToken) async {
    try {
      final response = await _dioClient.get('/sharing/public/$shareToken');
      return response.data;
    } catch (e) {
      throw Exception('Failed to get public file info: $e');
    }
  }

  String getPublicFileViewUrl(String shareToken) {
    return '${_dioClient.baseUrl}/public/share/$shareToken/view';
  }

  String getPublicFileDownloadUrl(String shareToken) {
    return '${_dioClient.baseUrl}/public/share/$shareToken/download';
  }

  String getPublicFileStreamUrl(String shareToken) {
    return '${_dioClient.baseUrl}/public/share/$shareToken/stream';
  }

  // File Access Logs
  Future<Map<String, dynamic>> getFileAccessLogs(
    String fileId, {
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
        if (action != null) 'action': action,
        if (userId != null) 'userId': userId,
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
      };

      final response = await _dioClient.get(
        '/sharing/files/$fileId/access-logs',
        queryParameters: queryParams,
      );
      return response.data;
    } catch (e) {
      throw Exception('Failed to get access logs: $e');
    }
  }

  // Helper method to check if user has specific permission for a file
  Future<bool> hasPermission(String fileId, AccessLevel requiredLevel) async {
    try {
      // This would require checking the current user's permissions
      // For now, we'll assume the user has the permission if they can access the file
      final permissions = await getFilePermissions(fileId);
      // Additional logic would be needed to check current user's permissions
      return true;
    } catch (e) {
      return false;
    }
  }

  // Generate shareable public link
  String generatePublicShareUrl(String shareToken) {
    return '${_dioClient.baseUrl}/public/share/$shareToken';
  }
}
