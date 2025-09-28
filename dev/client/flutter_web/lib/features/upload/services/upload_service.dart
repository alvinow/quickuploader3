import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/app_constants.dart';
import '../../files/models/file_model.dart';

class UploadService {
  final DioClient _dioClient = DioClient.instance;

  Future<UploadResponse> uploadFile(
    PlatformFile file, {
    Function(double)? onProgress,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      _validateFile(file);

      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          file.bytes!,
          filename: file.name,
        ),
        if (metadata != null) 'metadata': metadata,
      });

      final response = await _dioClient.upload(
        AppConstants.uploadEndpoint,
        formData: formData,
        onSendProgress: (sent, total) {
          if (onProgress != null && total > 0) {
            onProgress(sent / total);
          }
        },
      );

      return UploadResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<UploadResponse>> uploadMultipleFiles(
    List<PlatformFile> files, {
    Function(int, double)? onProgress,
    Map<String, dynamic>? metadata,
  }) async {
    final results = <UploadResponse>[];
    
    for (int i = 0; i < files.length; i++) {
      try {
        final result = await uploadFile(
          files[i],
          onProgress: (progress) {
            onProgress?.call(i, progress);
          },
          metadata: metadata,
        );
        results.add(result);
      } catch (e) {
        rethrow;
      }
    }
    
    return results;
  }

  void _validateFile(PlatformFile file) {
    if (file.bytes == null) {
      throw 'File data is not available';
    }

    final fileExtension = file.extension?.toLowerCase();
    if (fileExtension == null) {
      throw 'File type could not be determined';
    }

    final mimeType = _getMimeType(fileExtension);
    if (mimeType == null || !AppConstants.isFileTypeAllowed(mimeType)) {
      throw 'File type .$fileExtension is not allowed';
    }

    // Check type-specific file size limits
    if (!AppConstants.isFileSizeValidForType(file.size, mimeType)) {
      final maxSize = AppConstants.getMaxFileSizeForType(mimeType);
      final maxSizeFormatted = AppConstants.getMaxFileSizeFormattedForType(mimeType);
      final fileTypeCategory = AppConstants.getFileTypeCategory(mimeType);
      throw 'File size ${AppConstants.getFormattedFileSize(file.size)} exceeds maximum limit of $maxSizeFormatted for $fileTypeCategory files';
    }
  }

  String? _getMimeType(String extension) {
    final mimeTypes = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'pdf': 'application/pdf',
      'txt': 'text/plain',
      'mp4': 'video/mp4',
    };
    return mimeTypes[extension];
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;
      
      switch (statusCode) {
        case 400:
          return data['message'] ?? 'Invalid file or request';
        case 401:
          return 'Authentication required';
        case 413:
          return 'File too large';
        case 415:
          return 'File type not supported';
        case 422:
          return 'File validation failed';
        case 500:
          return 'Server error during upload';
        default:
          return data['message'] ?? 'Upload failed';
      }
    } else if (e.type == DioExceptionType.connectionTimeout) {
      return 'Upload timeout. Please check your connection.';
    } else if (e.type == DioExceptionType.sendTimeout) {
      return 'Upload timeout. File may be too large.';
    } else {
      return 'Network error during upload. Please try again.';
    }
  }
}