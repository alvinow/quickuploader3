import 'dart:typed_data';
import '../models/file_model.dart';
import 'file_service.dart';

class UnifiedFileService {
  final FileService _fileService = FileService();

  Future<List<FileItem>> getUserFiles() async {
    return await _fileService.getUserFiles();
  }

  Future<FileItem> getFileById(String fileId) async {
    return await _fileService.getFileById(fileId);
  }

  Future<List<FileItem>> getStarredFiles() async {
    return await _fileService.getStarredFiles();
  }

  Future<List<FileItem>> getTrashedFiles() async {
    return await _fileService.getTrashedFiles();
  }

  Future<FileItem> renameFile(String fileId, String newName) async {
    return await _fileService.renameFile(fileId, newName);
  }

  Future<FileItem> toggleStarred(String fileId) async {
    return await _fileService.toggleStarred(fileId);
  }

  Future<FileItem> moveToTrash(String fileId) async {
    return await _fileService.moveToTrash(fileId);
  }

  Future<FileItem> restoreFromTrash(String fileId) async {
    return await _fileService.restoreFromTrash(fileId);
  }

  Future<void> deleteFile(String fileId) async {
    return await _fileService.deleteFile(fileId);
  }

  Future<Map<String, dynamic>> emptyTrash() async {
    return await _fileService.emptyTrash();
  }

  Future<String> getDownloadUrl(String fileId) async {
    return await _fileService.getDownloadUrl(fileId);
  }

  Future<String> getStreamingUrl(String fileId) async {
    return await _fileService.getStreamingUrl(fileId);
  }

  Future<void> downloadFile(String fileId, String fileName) async {
    return await _fileService.downloadFile(fileId, fileName);
  }

  Future<void> authenticatedDownloadFile(String fileId, String fileName) async {
    return await _fileService.authenticatedDownloadFile(fileId, fileName);
  }

  /// Downloads file bytes
  Future<Uint8List> downloadFileBytes(
    String fileId, {
    Function(double)? onProgress,
    String? customDecryptionPassword,
  }) async {
    return await _fileService.downloadFileBytes(fileId);
  }

  /// Gets a preview URL for the file
  Future<String> getFilePreviewUrl(
    String fileId, {
    Function(double)? onProgress,
    String? customDecryptionPassword,
  }) async {
    return await _fileService.getDownloadUrl(fileId);
  }

  /// Checks if a file can be accessed
  Future<bool> canAccessFile(String fileId) async {
    return true; // All files are accessible without encryption
  }

  /// Gets a PDF thumbnail from the backend
  Future<Uint8List> getPdfThumbnail(
    String fileId, {
    int width = 300,
    int height = 400,
    int page = 1,
    int quality = 80,
  }) async {
    return await _fileService.getPdfThumbnail(
      fileId,
      width: width,
      height: height,
      page: page,
      quality: quality,
    );
  }

  /// Gets PDF info including page count
  Future<Map<String, dynamic>> getPdfInfo(String fileId) async {
    return await _fileService.getPdfInfo(fileId);
  }
}