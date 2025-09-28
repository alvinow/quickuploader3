import 'package:flutter/foundation.dart';
import '../models/file_model.dart';
import '../services/unified_file_service.dart';
import '../services/file_sharing_service.dart';
import '../services/thumbnail_preloader.dart';
import '../../../shared/enums/file_view_type.dart';
import '../../../core/cache/cache_manager.dart';

class FileProvider extends ChangeNotifier {
  final UnifiedFileService _fileService = UnifiedFileService();
  final FileSharingService _fileSharingService = FileSharingService();
  final ThumbnailPreloader _thumbnailPreloader = ThumbnailPreloader();
  final CacheManager _cacheManager = CacheManager();
  
  List<FileItem> _files = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _sortBy = 'date'; // 'date', 'name', 'size'
  bool _sortAscending = false;
  FileViewType _currentViewType = FileViewType.myFiles;

  List<FileItem> get files => _filteredAndSortedFiles;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;
  bool get hasFiles => _files.isNotEmpty;
  FileViewType get currentViewType => _currentViewType;
  UnifiedFileService get fileService => _fileService;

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
        // Shared files are handled separately - return empty list here
        filtered = [];
        break;
      case FileViewType.myFiles:
      case FileViewType.recent:
      default:
        // Show all files (not trashed)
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
        // Search in metadata title
        if (file.bookMetadata?.title != null &&
            file.bookMetadata!.title!.toLowerCase().contains(query)) {
          return true;
        }
        // Search in metadata creator/author
        if (file.bookMetadata?.creator != null &&
            file.bookMetadata!.creator!.toLowerCase().contains(query)) {
          return true;
        }
        // Search in metadata subject
        if (file.bookMetadata?.subject != null &&
            file.bookMetadata!.subject!.toLowerCase().contains(query)) {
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
        case 'date':
        default:
          comparison = a.uploadedAt.compareTo(b.uploadedAt);
          break;
      }
      
      return _sortAscending ? comparison : -comparison;
    });
    
    return filtered;
  }

  Future<void> loadFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.myFiles;

    try {
      // Clear all caches first to ensure fresh data
      await _cacheManager.clearAllCaches();
      clearThumbnailCache();

      _files = await _fileService.getUserFiles();
      notifyListeners();

      // Start preloading thumbnails in the background
      _preloadThumbnails();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshFiles() async {
    await loadFiles();
  }

  Future<bool> renameFile(String fileId, String newName) async {
    try {
      final updatedFile = await _fileService.renameFile(fileId, newName);
      final index = _files.indexWhere((file) => file.id == fileId);
      if (index != -1) {
        _files[index] = updatedFile;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError('Failed to rename file: $e');
      return false;
    }
  }

  Future<bool> toggleStarred(String fileId) async {
    try {
      final updatedFile = await _fileService.toggleStarred(fileId);
      final index = _files.indexWhere((file) => file.id == fileId);
      if (index != -1) {
        _files[index] = updatedFile;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError('Failed to toggle star: $e');
      return false;
    }
  }

  Future<bool> moveToTrash(String fileId) async {
    try {
      await _fileService.moveToTrash(fileId);
      // Reload files to ensure consistency instead of manually removing
      await refreshFiles();
      return true;
    } catch (e) {
      _setError('Failed to move to trash: $e');
      return false;
    }
  }

  Future<bool> restoreFromTrash(String fileId) async {
    try {
      await _fileService.restoreFromTrash(fileId);
      // Reload the current view to ensure consistency
      if (_currentViewType == FileViewType.trash) {
        await loadTrashedFiles();
      } else {
        await refreshFiles();
      }
      return true;
    } catch (e) {
      _setError('Failed to restore file: $e');
      return false;
    }
  }

  Future<bool> deleteFile(String fileId) async {
    try {
      await _fileService.deleteFile(fileId);
      // Reload the current view to ensure consistency
      if (_currentViewType == FileViewType.trash) {
        await loadTrashedFiles();
      } else {
        await refreshFiles();
      }
      return true;
    } catch (e) {
      _setError('Failed to delete file: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> emptyTrash() async {
    try {
      final result = await _fileService.emptyTrash();
      // Clear the files list if we're currently viewing trash
      if (_currentViewType == FileViewType.trash) {
        _files.clear();
        notifyListeners();
      }
      return result;
    } catch (e) {
      _setError('Failed to empty trash: $e');
      return null;
    }
  }

  Future<String?> getDownloadUrl(String fileId) async {
    try {
      return await _fileService.getDownloadUrl(fileId);
    } catch (e) {
      _setError('Failed to get download URL: $e');
      return null;
    }
  }

  Future<String?> getPreviewUrl(String fileId, {
    Function(double)? onProgress,
    String? customDecryptionPassword,
  }) async {
    try {
      return await _fileService.getFilePreviewUrl(
        fileId,
        onProgress: onProgress,
        customDecryptionPassword: customDecryptionPassword,
      );
    } catch (e) {
      _setError('Failed to get preview URL: $e');
      return null;
    }
  }

  Future<String?> getStreamingUrl(String fileId) async {
    try {
      return await _fileService.getStreamingUrl(fileId);
    } catch (e) {
      _setError('Failed to get streaming URL: $e');
      return null;
    }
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

  void addUploadedFile(FileItem file) {
    _files.insert(0, file);
    notifyListeners();
  }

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

  // New Drive-style methods
  void searchFiles(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void sortFiles(String sortBy) {
    setSortBy(sortBy);
  }

  Future<void> loadImageFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.images;
    
    try {
      _files = await _fileService.getUserFiles();
      notifyListeners();
      _preloadThumbnails();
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
      _files = await _fileService.getUserFiles();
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
      _files = await _fileService.getUserFiles();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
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

  Future<void> loadRecentFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.recent;
    
    try {
      _files = await _fileService.getUserFiles();
      _sortBy = 'date';
      _sortAscending = false;
      notifyListeners();
      _preloadThumbnails();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadStarredFiles() async {
    _setLoading(true);
    _clearError();
    _currentViewType = FileViewType.starred;
    
    try {
      _files = await _fileService.getStarredFiles();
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
      _files = await _fileService.getTrashedFiles();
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
      // For shared files, we need to clear the files list since 
      // shared files are handled by the AccessControlProvider
      _files = [];
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> pickAndUploadFiles() async {
    // This method should be called from UploadProvider
    // FileProvider doesn't handle file picking directly
  }

  /// Preload thumbnails in the background
  void _preloadThumbnails() {
    // Don't await this - let it run in the background
    _thumbnailPreloader.preloadThumbnails(_files).catchError((e) {
      // Silently handle preload errors - they shouldn't affect the UI
    });
  }

  /// Clear thumbnail preload cache when files are updated
  void clearThumbnailCache() {
    _thumbnailPreloader.clearPreloadStatus();
  }

  /// Clear all caches and force refresh thumbnails
  Future<void> clearAllCachesAndRefresh() async {
    try {
      // Clear all application caches
      await _cacheManager.clearAllCaches();

      // Clear thumbnail preload cache
      clearThumbnailCache();

      // Force refresh current files to reload thumbnails
      await refreshFiles();

      if (kDebugMode) {
        print('🔄 All caches cleared and files refreshed');
      }
    } catch (e) {
      _setError('Failed to clear caches: $e');
    }
  }

  /// Clear only image/thumbnail caches without full refresh
  Future<void> clearImageCaches() async {
    try {
      await _cacheManager.clearThumbnailCaches();
      clearThumbnailCache();
      notifyListeners(); // Trigger UI rebuild

      if (kDebugMode) {
        print('🖼️ Image caches cleared');
      }
    } catch (e) {
      _setError('Failed to clear image caches: $e');
    }
  }

  /// Force reload with cache busting
  Future<void> forceRefreshWithCacheBusting() async {
    _setLoading(true);
    _clearError();

    try {
      // Clear caches first
      await _cacheManager.clearAllCaches();
      clearThumbnailCache();

      // Reload files
      _files = await _fileService.getUserFiles();
      notifyListeners();

      // Preload thumbnails with cache busting
      _preloadThumbnails();

      if (kDebugMode) {
        print('🔄 Force refresh with cache busting completed');
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  /// Get thumbnail preloader instance for direct access
  ThumbnailPreloader get thumbnailPreloader => _thumbnailPreloader;

  // File Sharing Methods

  /// Update file visibility (public/private)
  Future<Map<String, dynamic>?> updateFileVisibility(String fileId, String visibility) async {
    try {
      final result = await _fileSharingService.updateFileVisibility(
        fileId: fileId,
        visibility: visibility,
      );
      
      // Update local file object if successful
      if (result != null) {
        final index = _files.indexWhere((file) => file.id == fileId);
        if (index != -1) {
          // Update the file in our local list
          final updatedFile = _files[index].copyWith(
            visibility: visibility,
            publicShareToken: result['publicShareToken'],
          );
          _files[index] = updatedFile;
          notifyListeners();
        }
      }
      
      return result;
    } catch (e) {
      _setError('Failed to update file visibility: $e');
      return null;
    }
  }

  /// Share file with a specific user
  Future<Map<String, dynamic>?> shareFileWithUser({
    required String fileId,
    required String userEmail,
    required String accessLevel,
    DateTime? expiresAt,
  }) async {
    try {
      return await _fileSharingService.shareFileWithUser(
        fileId: fileId,
        userEmail: userEmail,
        accessLevel: accessLevel,
        expiresAt: expiresAt,
      );
    } catch (e) {
      _setError('Failed to share file: $e');
      return null;
    }
  }

  /// Get file permissions
  Future<List<Map<String, dynamic>>> getFilePermissions(String fileId) async {
    try {
      return await _fileSharingService.getFilePermissions(fileId);
    } catch (e) {
      _setError('Failed to get file permissions: $e');
      return [];
    }
  }

  /// Get public file URLs
  String getPublicFileViewUrl(String shareToken) {
    return _fileSharingService.getPublicFileViewUrl(shareToken);
  }

  String getPublicFileDownloadUrl(String shareToken) {
    return _fileSharingService.getPublicFileDownloadUrl(shareToken);
  }

  String getPublicFileStreamUrl(String shareToken) {
    return _fileSharingService.getPublicFileStreamUrl(shareToken);
  }

  String getPublicFileInfoUrl(String shareToken) {
    return _fileSharingService.getPublicFileInfoUrl(shareToken);
  }

  /// Get file sharing service instance
  FileSharingService get fileSharingService => _fileSharingService;
}