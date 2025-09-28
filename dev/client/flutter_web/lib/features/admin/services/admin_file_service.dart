import '../../files/models/file_model.dart';
import '../../files/models/book_metadata_model.dart' as metadata_model;
import '../models/admin_file_model.dart';
import 'admin_service.dart';
import '../../../core/network/dio_client.dart';

/// Admin file service that converts AdminFile models to FileItem models
/// This allows admin to use the same UI components as regular users
class AdminFileService {
  final AdminService _adminService;

  AdminFileService(DioClient dioClient) : _adminService = AdminService(dioClient);

  /// Get all files from all users converted to FileItem format
  Future<List<FileItem>> getAllFiles({
    int page = 1,
    int limit = 10,
    String? search,
  }) async {
    final result = await _adminService.getAllFiles(
      page: page,
      limit: limit,
      search: search,
    );

    final files = (result['files'] as List)
        .map((json) => AdminFile.fromJson(json))
        .toList();

    return files.map(_convertToFileItem).toList();
  }

  /// Get all files without pagination (for full list operations)
  Future<List<FileItem>> getAllFilesUnpaginated() async {
    List<FileItem> allFiles = [];
    int page = 1;
    const limit = 50; // Larger batch size
    bool hasMore = true;

    while (hasMore) {
      final result = await _adminService.getAllFiles(
        page: page,
        limit: limit,
      );

      final files = (result['files'] as List)
          .map((json) => AdminFile.fromJson(json))
          .toList();

      final convertedFiles = files.map(_convertToFileItem).toList();
      allFiles.addAll(convertedFiles);

      // Check if there are more pages
      final totalPages = result['totalPages'] as int? ?? 1;
      hasMore = page < totalPages;
      page++;
    }

    return allFiles;
  }

  /// Get starred files from all users
  Future<List<FileItem>> getStarredFiles() async {
    final allFiles = await getAllFilesUnpaginated();
    return allFiles.where((file) => file.isStarred).toList();
  }

  /// Get trashed files from all users
  Future<List<FileItem>> getTrashedFiles() async {
    final allFiles = await getAllFilesUnpaginated();
    return allFiles.where((file) => file.isTrashed).toList();
  }

  /// Delete a file (admin can delete any file)
  Future<bool> deleteFile(String fileId) async {
    return await _adminService.deleteFile(fileId);
  }

  /// Get file by ID
  Future<FileItem?> getFileById(String fileId) async {
    try {
      final result = await _adminService.getFileById(fileId);
      final adminFile = AdminFile.fromJson(result);
      return _convertToFileItem(adminFile);
    } catch (e) {
      return null;
    }
  }

  /// Convert AdminFile to FileItem for compatibility with user UI components
  FileItem _convertToFileItem(AdminFile adminFile) {
    // Handle cases where userId might be null or incomplete
    String ownerEmail = 'Unknown User';
    String ownerId = 'unknown';

    if (adminFile.userId != null) {
      if (adminFile.userId!.email != null && adminFile.userId!.email!.isNotEmpty) {
        ownerEmail = adminFile.userId!.email!;
      }
      if (adminFile.userId!.id != null && adminFile.userId!.id!.isNotEmpty) {
        ownerId = adminFile.userId!.id!;
      }
    }

    return FileItem(
      id: adminFile.id,
      originalName: adminFile.originalName,
      fileName: adminFile.fileName,
      mimeType: adminFile.mimeType,
      size: adminFile.size,
      checksum: adminFile.checksum,
      uploadedAt: adminFile.createdAt, // Map createdAt to uploadedAt
      isStarred: adminFile.isStarred,
      isTrashed: adminFile.isTrashed,
      trashedAt: adminFile.trashedAt,
      visibility: adminFile.visibility,
      publicShareToken: adminFile.publicShareToken,
      // Handle encryption from admin file data
      isEncrypted: adminFile.isEncrypted ?? false,
      encryptionMetadata: null,
      // Metadata fields - include owner info and book metadata
      metadata: {
        'owner': ownerEmail, // Add owner info for admin
        'ownerId': ownerId,
        if (adminFile.bookMetadata != null) ...adminFile.bookMetadata!,
      },
      bookMetadata: adminFile.bookMetadata != null
          ? metadata_model.BookMetadata.fromJson(adminFile.bookMetadata!)
          : null,
      userId: ownerEmail, // Set userId for admin file access
    );
  }

  /// Admin file operations - now fully supported!

  /// Rename a file (admin can rename any file)
  Future<bool> renameFile(String fileId, String newName) async {
    try {
      await _adminService.renameFile(fileId, newName);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Toggle star status of a file (admin can star/unstar any file)
  Future<bool> toggleStarred(String fileId) async {
    try {
      await _adminService.toggleFileStar(fileId);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Move a file to trash (admin can trash any file)
  Future<bool> moveToTrash(String fileId) async {
    try {
      await _adminService.moveFileToTrash(fileId);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Restore a file from trash (admin can restore any file)
  Future<bool> restoreFromTrash(String fileId) async {
    try {
      await _adminService.restoreFileFromTrash(fileId);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Change file visibility (admin can change visibility of any file)
  Future<bool> changeVisibility(String fileId, String visibility) async {
    try {
      await _adminService.changeFileVisibility(fileId, visibility);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Empty trash (admin can empty entire trash)
  Future<Map<String, dynamic>?> emptyTrash() async {
    try {
      final result = await _adminService.emptyTrash();
      return result;
    } catch (e) {
      return null;
    }
  }

  /// Download file bytes (admin can download any file)
  Future<List<int>> downloadFileBytes(String fileId) async {
    try {
      return await _adminService.downloadFileBytes(fileId);
    } catch (e) {
      rethrow;
    }
  }
}