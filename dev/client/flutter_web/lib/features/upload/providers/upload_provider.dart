import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import '../services/upload_service.dart';
import '../../files/models/file_model.dart';
import '../../../core/constants/app_constants.dart';

class UploadProvider extends ChangeNotifier {
  final UploadService _uploadService = UploadService();
  
  final Map<String, UploadProgress> _uploadProgress = {};
  final List<UploadResponse> _uploadedFiles = [];
  bool _isUploading = false;
  String? _error;

  Map<String, UploadProgress> get uploadProgress => _uploadProgress;
  List<UploadResponse> get uploadedFiles => _uploadedFiles;
  bool get isUploading => _isUploading;
  String? get error => _error;
  bool get hasActiveUploads => _uploadProgress.values.any((p) => !p.isCompleted && !p.hasError);


  Future<void> pickAndUploadFiles() async {
    try {
      // Starting file picker
      
      // Clear any previous errors
      _clearError();
      
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        withData: true,
        type: FileType.any,
        dialogTitle: 'Select files to upload',
      );

      // File picker completed
      
      if (result != null && result.files.isNotEmpty) {
        // Starting upload
        await uploadFiles(result.files);
      } else {
        // No files selected
      }
    } catch (e) {
      // Error in file picker
      _setError('Failed to pick files: $e');
    }
  }

  Future<void> uploadFiles(List<PlatformFile> files) async {
    _clearError();
    
    // Validate files before upload
    final validationResults = <String, String>{};
    final validFiles = <PlatformFile>[];
    
    for (final file in files) {
      final validation = _validateFileBeforeUpload(file);
      if (validation != null) {
        validationResults[file.name] = validation;
      } else {
        validFiles.add(file);
      }
    }
    
    // Show validation errors if any
    if (validationResults.isNotEmpty) {
      final errorMessages = validationResults.entries
          .map((entry) => '${entry.key}: ${entry.value}')
          .join('\n');
      _setError('File validation failed:\n$errorMessages');
      return;
    }
    
    if (validFiles.isEmpty) {
      _setError('No valid files to upload');
      return;
    }

    _setUploading(true);

    try {
      for (final file in validFiles) {
        _uploadProgress[file.name] = UploadProgress(
          fileName: file.name,
          bytesUploaded: 0,
          totalBytes: file.size,
        );
      }
      notifyListeners();

      for (final file in validFiles) {
        if (_uploadProgress[file.name]?.hasError == true) continue;

        try {
          final UploadResponse response;
          
          response = await _uploadService.uploadFile(
            file,
            onProgress: (progress) {
              _updateProgress(file.name, progress);
            },
          );

          _completeUpload(file.name);
          _uploadedFiles.add(response);
        } catch (e) {
          _setUploadError(file.name, e.toString());
        }
      }
    } catch (e) {
      _setError('Upload failed: $e');
    } finally {
      _setUploading(false);
    }
  }

  Future<void> uploadFile(PlatformFile file) async {
    await uploadFiles([file]);
  }

  void _updateProgress(String fileName, double progress) {
    final currentProgress = _uploadProgress[fileName];
    if (currentProgress != null) {
      final totalBytes = currentProgress.totalBytes;
      final bytesUploaded = (totalBytes * progress).round();
      
      _uploadProgress[fileName] = currentProgress.copyWith(
        bytesUploaded: bytesUploaded,
      );
      notifyListeners();
    }
  }

  void _completeUpload(String fileName) {
    final currentProgress = _uploadProgress[fileName];
    if (currentProgress != null) {
      _uploadProgress[fileName] = currentProgress.copyWith(
        bytesUploaded: currentProgress.totalBytes,
        isCompleted: true,
      );
      notifyListeners();
    }
  }

  void _setUploadError(String fileName, String error) {
    final currentProgress = _uploadProgress[fileName];
    if (currentProgress != null) {
      _uploadProgress[fileName] = currentProgress.copyWith(
        error: error,
      );
      notifyListeners();
    }
  }

  void retryUpload(String fileName) {
    final progress = _uploadProgress[fileName];
    if (progress != null && progress.hasError) {
      // Find the original file and retry upload
      // This would require storing the original file reference
      // For now, we'll just clear the error state
      _uploadProgress[fileName] = progress.copyWith(
        error: null,
        bytesUploaded: 0,
        isCompleted: false,
      );
      notifyListeners();
    }
  }

  void removeUpload(String fileName) {
    _uploadProgress.remove(fileName);
    notifyListeners();
  }

  void clearCompleted() {
    _uploadProgress.removeWhere((key, value) => value.isCompleted);
    notifyListeners();
  }

  void clearAll() {
    _uploadProgress.clear();
    _uploadedFiles.clear();
    _clearError();
    notifyListeners();
  }

  void _setUploading(bool uploading) {
    _isUploading = uploading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }

  /// Validate file before upload and return error message if invalid
  String? _validateFileBeforeUpload(PlatformFile file) {
    // Check if file data is available
    if (file.bytes == null || file.bytes!.isEmpty) {
      return 'File data is not available';
    }

    // Get file extension and mime type
    final fileExtension = file.extension?.toLowerCase();
    if (fileExtension == null) {
      return 'File type could not be determined';
    }

    final mimeType = _getMimeType(fileExtension);
    if (mimeType == null) {
      return 'File type .$fileExtension is not supported';
    }

    // Check if file type is allowed
    if (!AppConstants.isFileTypeAllowed(mimeType)) {
      final allowedExts = AppConstants.getAllowedExtensionsForDisplay().join(', ');
      return 'File type .$fileExtension is not allowed. Allowed types: $allowedExts';
    }

    // Check type-specific file size limits
    if (!AppConstants.isFileSizeValidForType(file.size, mimeType)) {
      final maxSizeFormatted = AppConstants.getMaxFileSizeFormattedForType(mimeType);
      final fileTypeCategory = AppConstants.getFileTypeCategory(mimeType);
      final currentSizeFormatted = AppConstants.getFormattedFileSize(file.size);
      return 'File size $currentSizeFormatted exceeds maximum limit of $maxSizeFormatted for $fileTypeCategory files';
    }

    return null; // File is valid
  }

  /// Get MIME type from file extension
  String? _getMimeType(String extension) {
    final mimeTypes = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'webp': 'image/webp',
      'pdf': 'application/pdf',
      'txt': 'text/plain',
      'csv': 'text/csv',
      'mp4': 'video/mp4',
      'webm': 'video/webm',
      'mp3': 'audio/mp3',
      'wav': 'audio/wav',
      'zip': 'application/zip',
    };
    return mimeTypes[extension.toLowerCase()];
  }
}