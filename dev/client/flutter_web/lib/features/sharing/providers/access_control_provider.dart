import 'package:flutter/foundation.dart';
import '../models/access_control_model.dart';
import '../services/access_control_service.dart';

class AccessControlProvider extends ChangeNotifier {
  final AccessControlService _accessControlService;

  AccessControlProvider(this._accessControlService);

  // State variables
  bool _isLoading = false;
  String? _error;
  FileVisibilityInfo? _currentFileVisibility;
  List<FilePermission> _filePermissions = [];
  List<SharedFile> _sharedWithMeFiles = [];
  Map<String, dynamic>? _accessLogs;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  FileVisibilityInfo? get currentFileVisibility => _currentFileVisibility;
  List<FilePermission> get filePermissions => _filePermissions;
  List<FilePermission>? get currentFilePermissions => _filePermissions;
  List<SharedFile> get sharedWithMeFiles => _sharedWithMeFiles;
  Map<String, dynamic>? get accessLogs => _accessLogs;

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Set error state
  void _setError(String error) {
    _error = error;
    _isLoading = false;
    notifyListeners();
  }

  // File Visibility Management
  Future<void> loadFileVisibility(String fileId) async {
    _setLoading(true);
    try {
      _currentFileVisibility = await _accessControlService.getFileVisibility(fileId);
      _error = null;
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateFileVisibility(String fileId, FileVisibility visibility) async {
    _setLoading(true);
    try {
      final request = UpdateVisibilityRequest(
        visibility: visibility,
        generatePublicLink: visibility == FileVisibility.public,
      );
      
      _currentFileVisibility = await _accessControlService.updateFileVisibility(fileId, request);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Permission Management
  Future<void> loadFilePermissions(String fileId) async {
    _setLoading(true);
    try {
      _filePermissions = await _accessControlService.getFilePermissions(fileId);
      _error = null;
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> shareFileWithUser(String fileId, ShareFileRequest request) async {
    try {
      final permission = await _accessControlService.shareFileWithUser(fileId, request);
      _filePermissions.add(permission);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> shareFileWithUserEmail(String fileId, String userEmail, AccessLevel accessLevel, {DateTime? expiresAt}) async {
    try {
      final request = ShareFileRequest(
        userEmail: userEmail,
        accessLevel: accessLevel,
        expiresAt: expiresAt,
      );
      
      final permission = await _accessControlService.shareFileWithUser(fileId, request);
      _filePermissions.add(permission);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> bulkShareFile(String fileId, List<ShareFileRequest> shares) async {
    _setLoading(true);
    try {
      final request = BulkShareRequest(shares: shares);
      final result = await _accessControlService.bulkShareFile(fileId, request);
      
      // Reload permissions to get the updated list
      await loadFilePermissions(fileId);
      _error = null;
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updatePermission(String fileId, String userId, AccessLevel accessLevel, {DateTime? expiresAt}) async {
    try {
      await _accessControlService.updatePermission(fileId, userId, accessLevel, expiresAt: expiresAt);
      
      // Update the permission in the local list
      final index = _filePermissions.indexWhere((p) => p.userId == userId);
      if (index != -1) {
        _filePermissions[index] = _filePermissions[index].copyWith(
          accessLevel: accessLevel,
          expiresAt: expiresAt,
        );
      }
      
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> revokePermission(String fileId, String userId) async {
    try {
      await _accessControlService.revokePermission(fileId, userId);
      
      // Remove the permission from the local list
      _filePermissions.removeWhere((p) => p.userId == userId);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> updateUserPermission(String fileId, String userId, AccessLevel accessLevel) async {
    return await updatePermission(fileId, userId, accessLevel);
  }

  Future<bool> removeUserPermission(String fileId, String userId) async {
    return await revokePermission(fileId, userId);
  }

  // Shared With Me
  Future<void> loadSharedWithMeFiles() async {
    _setLoading(true);
    try {
      _sharedWithMeFiles = await _accessControlService.getSharedWithMeFiles();
      _error = null;
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Access Logs
  Future<void> loadAccessLogs(String fileId, {
    String? action,
    String? userId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int limit = 50,
  }) async {
    _setLoading(true);
    try {
      _accessLogs = await _accessControlService.getFileAccessLogs(
        fileId,
        action: action,
        userId: userId,
        startDate: startDate,
        endDate: endDate,
        page: page,
        limit: limit,
      );
      _error = null;
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Public File Access
  Future<Map<String, dynamic>?> getPublicFileInfo(String shareToken) async {
    _setLoading(true);
    try {
      final info = await _accessControlService.getPublicFileInfo(shareToken);
      _error = null;
      return info;
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Helper methods
  String getPublicShareUrl(String shareToken) {
    return _accessControlService.generatePublicShareUrl(shareToken);
  }

  String getPublicFileViewUrl(String shareToken) {
    return _accessControlService.getPublicFileViewUrl(shareToken);
  }

  String getPublicFileDownloadUrl(String shareToken) {
    return _accessControlService.getPublicFileDownloadUrl(shareToken);
  }

  // Clear all data
  void clear() {
    _currentFileVisibility = null;
    _filePermissions = [];
    _sharedWithMeFiles = [];
    _accessLogs = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}

// Extension to add copyWith method to FilePermission
extension FilePermissionCopyWith on FilePermission {
  FilePermission copyWith({
    String? id,
    String? fileId,
    String? userId,
    String? userEmail,
    String? userName,
    AccessLevel? accessLevel,
    String? grantedBy,
    DateTime? grantedAt,
    DateTime? expiresAt,
    bool? isActive,
  }) {
    return FilePermission(
      id: id ?? this.id,
      fileId: fileId ?? this.fileId,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      userName: userName ?? this.userName,
      accessLevel: accessLevel ?? this.accessLevel,
      grantedBy: grantedBy ?? this.grantedBy,
      grantedAt: grantedAt ?? this.grantedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      isActive: isActive ?? this.isActive,
    );
  }
}