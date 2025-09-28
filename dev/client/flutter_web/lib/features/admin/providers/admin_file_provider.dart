import 'package:flutter/foundation.dart';
import '../../files/models/file_model.dart';
import '../services/admin_file_service.dart';
import '../../../shared/enums/file_view_type.dart';
import '../../../core/network/dio_client.dart';

/// Admin file provider that manages files from all users
/// Uses the same interface as FileProvider for compatibility with user UI components
class AdminFileProvider extends ChangeNotifier {
  final AdminFileService _adminFileService;

  List<FileItem> _files = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _sortBy = 'date'; // 'date', 'name', 'size'
  bool _sortAscending = false;
  FileViewType _currentViewType = FileViewType.myFiles;

  AdminFileProvider() : _adminFileService = AdminFileService(DioClient.instance);

  // Getters - same interface as FileProvider
  List<FileItem> get files => _filteredAndSortedFiles;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;
  bool get hasFiles => _files.isNotEmpty;
  FileViewType get currentViewType => _currentViewType;

  List<FileItem> get _filteredAndSortedFiles {
    var filtered = _files;

    // Apply view type filter
    switch (_currentViewType) {
      case FileViewType.images:
        filtered = filtered.where((file) => file.isImage).toList();
        break;
      case FileViewType.documents:
        filtered = filtered.where((file) => file.isPdf || file.isText).toList();
        break;
      case FileViewType.videos:
        filtered = filtered.where((file) => file.isVideo).toList();
        break;
      case FileViewType.starred:
        filtered = filtered.where((file) => file.isStarred).toList();
        break;
      case FileViewType.trash:
        filtered = filtered.where((file) => file.isTrashed).toList();
        break;
      case FileViewType.sharedWithMe:
        // For admin, we might show public files or files shared with admin
        filtered = filtered.where((file) => file.isPublic).toList();
        break;
      case FileViewType.myFiles:
      case FileViewType.recent:
      default:
        // Show all files (not trashed) - this is different from user view
        filtered = filtered.where((file) => !file.isTrashed).toList();
        break;
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((file) {
        final query = _searchQuery.toLowerCase();
        // Search in file name
        if (file.originalName.toLowerCase().contains(query)) {
          return true;
        }
        // Search in mime type
        if (file.mimeType.toLowerCase().contains(query)) {
          return true;
        }
        // Search in owner email (admin-specific)
        if (file.metadata?['owner'] != null &&
            file.metadata!['owner'].toString().toLowerCase().contains(query)) {
          return true;
        }
        return false;
      }).toList();
    }

    // Apply sorting
    filtered.sort((a, b) {
      int comparison = 0;

      switch (_sortBy) {
        case 'name':
          comparison = a.originalName.compareTo(b.originalName);
          break;
        case 'size':
          comparison = a.size.compareTo(b.size);
          break;
        case 'owner':
          // Admin-specific sorting by owner
          final ownerA = a.metadata?['owner']?.toString() ?? '';
          final ownerB = b.metadata?['owner']?.toString() ?? '';
          comparison = ownerA.compareTo(ownerB);
          break;
        case 'date':
        default:
          comparison = a.uploadedAt.compareTo(b.uploadedAt);
          break;
      }

      return _sortAscending ? comparison : -comparison;
    });

    return filtered;
  }

  /// Load all files from all users
  Future<void> loadFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.myFiles;

    try {
      _files = await _adminFileService.getAllFilesUnpaginated();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh files
  Future<void> refreshFiles() async {
    await loadFiles();
  }

  /// Load files by type
  Future<void> loadImageFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.images;

    try {
      _files = await _adminFileService.getAllFilesUnpaginated();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadDocumentFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.documents;

    try {
      _files = await _adminFileService.getAllFilesUnpaginated();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadVideoFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.videos;

    try {
      _files = await _adminFileService.getAllFilesUnpaginated();
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadStarredFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.starred;

    try {
      _files = await _adminFileService.getStarredFiles();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadTrashedFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.trash;

    try {
      _files = await _adminFileService.getTrashedFiles();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadRecentFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.recent;

    try {
      _files = await _adminFileService.getAllFilesUnpaginated();
      _sortBy = 'date';
      _sortAscending = false;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadSharedWithMeFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.sharedWithMe;

    try {
      _files = await _adminFileService.getAllFilesUnpaginated();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// Admin-specific file operations
  Future<bool> deleteFile(String fileId) async {
    try {
      final success = await _adminFileService.deleteFile(fileId);
      if (success) {
        // Remove from local list
        _files.removeWhere((file) => file.id == fileId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      _setError('Failed to delete file: $e');
      return false;
    }
  }

  // Search and filter methods
  void searchFiles(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortBy(String sortBy) {
    if (_sortBy == sortBy) {
      _sortAscending = !_sortAscending;
    } else {
      _sortBy = sortBy;
      _sortAscending = false;
    }
    notifyListeners();
  }

  void sortFiles(String sortBy) {
    setSortBy(sortBy);
  }

  void filterByType(String type) {
    switch (type.toLowerCase()) {
      case 'image':
        loadImageFiles();
        break;
      case 'document':
        loadDocumentFiles();
        break;
      case 'video':
        loadVideoFiles();
        break;
    }
  }

  // Statistics methods
  List<FileItem> getFilesByType(String type) {
    switch (type.toLowerCase()) {
      case 'images':
        return _files.where((file) => file.isImage).toList();
      case 'videos':
        return _files.where((file) => file.isVideo).toList();
      case 'documents':
        return _files.where((file) => file.isPdf || file.isText).toList();
      default:
        return _files;
    }
  }

  Map<String, int> getFileStats() {
    return {
      'total': _files.length,
      'images': _files.where((file) => file.isImage).length,
      'videos': _files.where((file) => file.isVideo).length,
      'documents': _files.where((file) => file.isPdf || file.isText).length,
      'totalSize': _files.fold(0, (sum, file) => sum + file.size),
    };
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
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

  // Admin file operations - now supported!
  Future<bool> renameFile(String fileId, String newName) async {
    try {
      final success = await _adminFileService.renameFile(fileId, newName);
      if (success) {
        // Update the local file list
        final fileIndex = _files.indexWhere((file) => file.id == fileId);
        if (fileIndex != -1) {
          _files[fileIndex] = _files[fileIndex].copyWith(originalName: newName);
          notifyListeners();
        }
      }
      return success;
    } catch (e) {
      _setError('Failed to rename file: $e');
      return false;
    }
  }

  Future<bool> toggleStarred(String fileId) async {
    try {
      final success = await _adminFileService.toggleStarred(fileId);
      if (success) {
        // Update the local file list
        final fileIndex = _files.indexWhere((file) => file.id == fileId);
        if (fileIndex != -1) {
          _files[fileIndex] = _files[fileIndex].copyWith(isStarred: !_files[fileIndex].isStarred);
          notifyListeners();
        }
      }
      return success;
    } catch (e) {
      _setError('Failed to toggle star status: $e');
      return false;
    }
  }

  Future<bool> moveToTrash(String fileId) async {
    try {
      final success = await _adminFileService.moveToTrash(fileId);
      if (success) {
        // Update the local file list
        final fileIndex = _files.indexWhere((file) => file.id == fileId);
        if (fileIndex != -1) {
          _files[fileIndex] = _files[fileIndex].copyWith(
            isTrashed: true,
            trashedAt: DateTime.now(),
          );
          notifyListeners();
        }
      }
      return success;
    } catch (e) {
      _setError('Failed to move file to trash: $e');
      return false;
    }
  }

  Future<bool> restoreFromTrash(String fileId) async {
    try {
      final success = await _adminFileService.restoreFromTrash(fileId);
      if (success) {
        // Update the local file list
        final fileIndex = _files.indexWhere((file) => file.id == fileId);
        if (fileIndex != -1) {
          _files[fileIndex] = _files[fileIndex].copyWith(
            isTrashed: false,
            trashedAt: null,
          );
          notifyListeners();
        }
      }
      return success;
    } catch (e) {
      _setError('Failed to restore file from trash: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> emptyTrash() async {
    try {
      final result = await _adminFileService.emptyTrash();
      if (result != null) {
        // Remove all trashed files from local list
        _files.removeWhere((file) => file.isTrashed);
        notifyListeners();
      }
      return result;
    } catch (e) {
      _setError('Failed to empty trash: $e');
      return null;
    }
  }

  Future<bool> changeVisibility(String fileId, String visibility) async {
    try {
      final success = await _adminFileService.changeVisibility(fileId, visibility);
      if (success) {
        // Update the local file list
        final fileIndex = _files.indexWhere((file) => file.id == fileId);
        if (fileIndex != -1) {
          _files[fileIndex] = _files[fileIndex].copyWith(
            visibility: visibility,
          );
          notifyListeners();
        }
      }
      return success;
    } catch (e) {
      _setError('Failed to change file visibility: $e');
      return false;
    }
  }

  // Download methods (admin can download any file)
  Future<String?> getDownloadUrl(String fileId) async {
    try {
      // Use regular download endpoint - admin should have access
      return 'http://localhost:3001/api/upload/download/$fileId';
    } catch (e) {
      _setError('Failed to get download URL: $e');
      return null;
    }
  }

  Future<List<int>> downloadFileBytes(String fileId) async {
    try {
      return await _adminFileService.downloadFileBytes(fileId);
    } catch (e) {
      _setError('Failed to download file: $e');
      rethrow;
    }
  }

  // Alias for compatibility with AdminFileGridView
  Future<bool> toggleStar(String fileId) async {
    return await toggleStarred(fileId);
  }

  Future<String?> getPreviewUrl(String fileId, {
    Function(double)? onProgress,
    String? customDecryptionPassword,
  }) async {
    try {
      // Use regular preview endpoint - admin should have access
      return 'http://localhost:3001/api/upload/preview/$fileId';
    } catch (e) {
      _setError('Failed to get preview URL: $e');
      return null;
    }
  }

  Future<String?> getStreamingUrl(String fileId) async {
    try {
      // Use regular streaming endpoint - admin should have access
      return 'http://localhost:3001/api/upload/stream/$fileId';
    } catch (e) {
      _setError('Failed to get streaming URL: $e');
      return null;
    }
  }
}