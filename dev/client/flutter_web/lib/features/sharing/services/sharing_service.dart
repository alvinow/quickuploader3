import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../models/sharing_model.dart';
import '../models/access_control_model.dart';

class SharingService {
  final DioClient _dioClient;

  SharingService(this._dioClient);

  /// Create a new share link for a file
  Future<ShareLink?> createShareLink(String fileId, ShareSettings settings) async {
    try {
      final response = await _dioClient.post(
        '/sharing/files/$fileId/share',
        data: {
          'userEmail': settings.userEmail,
          'accessLevel': settings.permission.name,
          'expiresAt': settings.expiresAt?.toIso8601String(),
        },
      );

      if (response.statusCode == 201 && response.data != null) {
        return ShareLink.fromJson(response.data);
      }
      return null;
    } catch (e) {
      // Error creating share link
      return null;
    }
  }

  /// Get all share links for a file
  Future<List<ShareLink>> getShareLinks(String fileId) async {
    try {
      final response = await _dioClient.get('/sharing/files/$fileId/permissions');

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data.map((json) => ShareLink.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      // Error fetching share links
      return [];
    }
  }

  /// Update a share link
  Future<ShareLink?> updateShareLink(String fileId, String userId, ShareSettings settings) async {
    try {
      final response = await _dioClient.put(
        '/sharing/files/$fileId/permissions/$userId',
        data: {
          'accessLevel': settings.permission.name,
          'expiresAt': settings.expiresAt?.toIso8601String(),
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return ShareLink.fromJson(response.data);
      }
      return null;
    } catch (e) {
      // Error updating share link
      return null;
    }
  }

  /// Delete a share link
  Future<bool> deleteShareLink(String fileId, String userId) async {
    try {
      final response = await _dioClient.delete('/sharing/files/$fileId/permissions/$userId');
      return response.statusCode == 200;
    } catch (e) {
      // Error deleting share link
      return false;
    }
  }

  /// Get access logs for a file
  Future<List<AccessLog>> getAccessLogs(String fileId) async {
    try {
      final response = await _dioClient.get('/sharing/files/$fileId/access-logs');

      if (response.statusCode == 200 && response.data != null) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data.map((json) => AccessLog.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      // Error fetching access logs
      return [];
    }
  }

  /// Update file visibility (private/public)
  Future<bool> updateFileVisibility(String fileId, String visibility, {bool generatePublicLink = false}) async {
    try {
      final response = await _dioClient.put(
        '/sharing/files/$fileId/visibility',
        data: {
          'visibility': visibility,
          'generatePublicLink': generatePublicLink,
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      // Error updating file visibility
      return false;
    }
  }

  /// Get public file info (for shared links)
  Future<Map<String, dynamic>?> getPublicFileInfo(String token) async {
    try {
      final response = await _dioClient.get('/sharing/public/$token');

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      // Error fetching public file info
      return null;
    }
  }

  /// Access a shared file (for public access)
  Future<String?> accessSharedFile(String token, {String? password}) async {
    try {
      final response = await _dioClient.post(
        '/public/share/$token/access',
        data: password != null ? {'password': password} : null,
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data['downloadUrl'] as String?;
      }
      return null;
    } catch (e) {
      // Error accessing shared file
      return null;
    }
  }
}