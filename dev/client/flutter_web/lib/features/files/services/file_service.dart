import 'dart:typed_data';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/app_constants.dart';
import '../models/file_model.dart';
import '../models/book_metadata_model.dart';

class FileService {
  final DioClient _dioClient = DioClient.instance;

  Future<List<FileItem>> getUserFiles() async {
    try {
      final response = await _dioClient.get(AppConstants.uploadEndpoint);
      
      final List<dynamic> data = response.data;
      return data.map((json) => FileItem.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<FileItem> getFileById(String fileId) async {
    try {
      final response = await _dioClient.get('${AppConstants.uploadEndpoint}/$fileId');
      
      return FileItem.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<FileItem>> getStarredFiles() async {
    try {
      final response = await _dioClient.get('${AppConstants.uploadEndpoint}/starred');
      
      final List<dynamic> data = response.data;
      return data.map((json) => FileItem.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<FileItem>> getTrashedFiles() async {
    try {
      final response = await _dioClient.get('${AppConstants.uploadEndpoint}/trash');
      
      final List<dynamic> data = response.data;
      return data.map((json) => FileItem.fromJson(json)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<FileItem> renameFile(String fileId, String newName) async {
    try {
      final response = await _dioClient.put(
        '${AppConstants.uploadEndpoint}/$fileId/rename',
        data: {'name': newName},
      );
      
      return FileItem.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<FileItem> toggleStarred(String fileId) async {
    try {
      final response = await _dioClient.patch('${AppConstants.uploadEndpoint}/$fileId/star');
      
      return FileItem.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<FileItem> moveToTrash(String fileId) async {
    try {
      final response = await _dioClient.patch('${AppConstants.uploadEndpoint}/$fileId/trash');
      
      return FileItem.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<FileItem> restoreFromTrash(String fileId) async {
    try {
      final response = await _dioClient.patch('${AppConstants.uploadEndpoint}/$fileId/restore');
      
      return FileItem.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteFile(String fileId) async {
    try {
      await _dioClient.delete('${AppConstants.uploadEndpoint}/$fileId');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> emptyTrash() async {
    try {
      final response = await _dioClient.delete('${AppConstants.uploadEndpoint}/trash/empty');
      return response.data;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<String> getDownloadUrl(String fileId) async {
    try {
      return '${AppConstants.baseUrl}${AppConstants.uploadEndpoint}/$fileId/download';
    } catch (e) {
      throw 'Failed to generate download URL';
    }
  }

  Future<String> getStreamingUrl(String fileId) async {
    try {
      final response = await _dioClient.get('${AppConstants.downloadEndpoint}/$fileId/streaming-url');
      return response.data['streamingUrl'] as String;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> downloadFile(String fileId, String fileName) async {
    try {
      // For web, we'll use URL launcher to trigger download
      final downloadUrl = await getDownloadUrl(fileId);
      // The actual download will be handled by the browser
      throw UnimplementedError('Use authenticatedDownloadFile method for web downloads');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Downloads file with authentication and triggers browser download using data URL
  Future<void> authenticatedDownloadFile(String fileId, String fileName) async {
    try {
      // Get file bytes using authenticated request
      final fileBytes = await downloadFileBytes(fileId);

      // Create data URL for download
      final base64Data = base64Encode(fileBytes);
      final dataUrl = 'data:application/octet-stream;base64,$base64Data';

      // Use url_launcher to open data URL which should trigger download
      final uri = Uri.parse(dataUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        throw 'Could not launch download URL';
      }

    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Downloads file bytes for plaintext files
  Future<Uint8List> downloadFileBytes(
    String fileId, {
    Function(double)? onProgress,
    bool bustCache = true,
  }) async {
    try {
      String downloadUrl = '${AppConstants.baseUrl}${AppConstants.uploadEndpoint}/$fileId/download';

      // Add cache-busting parameter to force fresh requests
      if (bustCache) {
        downloadUrl += '?v=${DateTime.now().millisecondsSinceEpoch}';
      }

      final response = await _dioClient.downloadBytes(
        downloadUrl,
        onReceiveProgress: (received, total) {
          if (onProgress != null && total > 0) {
            onProgress(received / total);
          }
        },
      );

      return response.data as Uint8List;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Gets a PDF thumbnail from the backend
  Future<Uint8List> getPdfThumbnail(
    String fileId, {
    int width = 300,
    int height = 400,
    int page = 1,
    int quality = 80,
    bool bustCache = true,
  }) async {
    try {
      String thumbnailUrl = '/thumbnail/pdf/$fileId?width=$width&height=$height&page=$page&quality=$quality';

      // Add cache-busting parameter to force fresh requests
      if (bustCache) {
        thumbnailUrl += '&v=${DateTime.now().millisecondsSinceEpoch}';
      }

      final response = await _dioClient.downloadBytes(thumbnailUrl);

      return response.data as Uint8List;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Gets PDF info including page count
  Future<Map<String, dynamic>> getPdfInfo(String fileId) async {
    try {
      final response = await _dioClient.get('/thumbnail/pdf/$fileId/info');

      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Gets book metadata for a file
  Future<BookMetadata?> getFileMetadata(String fileId) async {
    try {
      final response = await _dioClient.get('${AppConstants.uploadEndpoint}/$fileId/metadata');
      
      if (response.data == null) {
        return null;
      }
      
      return BookMetadata.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      throw _handleError(e);
    }
  }

  /// Updates book metadata for a file
  Future<BookMetadata> updateFileMetadata(
    String fileId,
    Map<String, dynamic> metadataUpdates,
  ) async {
    try {
      final response = await _dioClient.put(
        '${AppConstants.uploadEndpoint}/$fileId/metadata',
        data: metadataUpdates,
      );
      
      return BookMetadata.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;
      
      switch (statusCode) {
        case 400:
          return data['message'] ?? 'Invalid request';
        case 401:
          return 'Authentication required';
        case 403:
          return 'Access denied';
        case 404:
          return 'File not found';
        case 500:
          return 'Server error. Please try again later.';
        default:
          return data['message'] ?? 'An error occurred';
      }
    } else if (e.type == DioExceptionType.connectionTimeout) {
      return 'Connection timeout. Please check your internet connection.';
    } else if (e.type == DioExceptionType.receiveTimeout) {
      return 'Server response timeout. Please try again.';
    } else {
      return 'Network error. Please check your connection.';
    }
  }
}