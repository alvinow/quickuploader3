import 'package:flutter/foundation.dart';
import '../models/sharing_model.dart';
import '../services/sharing_service.dart';

class SharingProvider extends ChangeNotifier {
  final SharingService _sharingService;

  SharingProvider(this._sharingService);

  // State variables
  bool _isLoading = false;
  String? _error;
  List<ShareLink> _shareLinks = [];
  List<AccessLog> _accessLogs = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<ShareLink> get shareLinks => _shareLinks;
  List<AccessLog> get accessLogs => _accessLogs;

  // Helper getters
  bool get hasShareLinks => _shareLinks.isNotEmpty;
  List<ShareLink> get activeShareLinks => _shareLinks.where((link) => link.isUsable).toList();

  /// Create a new share link
  Future<ShareLink?> createShareLink(String fileId, ShareSettings settings) async {
    _setLoading(true);
    _clearError();

    try {
      final shareLink = await _sharingService.createShareLink(fileId, settings);
      
      if (shareLink != null) {
        _shareLinks.add(shareLink);
        _sortShareLinks();
        notifyListeners();
      }
      
      return shareLink;
    } catch (e) {
      _setError('Failed to create share link: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  /// Load share links for a file
  Future<void> loadShareLinks(String fileId) async {
    _setLoading(true);
    _clearError();

    try {
      _shareLinks = await _sharingService.getShareLinks(fileId);
      _sortShareLinks();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load share links: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Update an existing share link
  Future<bool> updateShareLink(String fileId, String userId, ShareSettings settings) async {
    _setLoading(true);
    _clearError();

    try {
      final updatedLink = await _sharingService.updateShareLink(fileId, userId, settings);
      
      if (updatedLink != null) {
        final index = _shareLinks.indexWhere((link) => link.id == userId);
        if (index != -1) {
          _shareLinks[index] = updatedLink;
          _sortShareLinks();
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      _setError('Failed to update share link: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete a share link
  Future<bool> deleteShareLink(String fileId, String userId) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await _sharingService.deleteShareLink(fileId, userId);
      
      if (success) {
        _shareLinks.removeWhere((link) => link.id == userId);
        notifyListeners();
      }
      
      return success;
    } catch (e) {
      _setError('Failed to delete share link: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Toggle share link active status (removed - not available in new API)
  Future<bool> toggleShareLinkStatus(String shareLinkId) async {
    try {
      // This method is no longer available in the new sharing API
      // Users should update permissions instead
      _setError('Toggle status not available. Use update permissions instead.');
      return false;
    } catch (e) {
      _setError('Failed to toggle share link status: $e');
      return false;
    }
  }

  /// Load access logs for a share link
  Future<void> loadAccessLogs(String shareLinkId) async {
    _setLoading(true);
    _clearError();

    try {
      _accessLogs = await _sharingService.getAccessLogs(shareLinkId);
      _accessLogs.sort((a, b) => b.accessedAt.compareTo(a.accessedAt));
      notifyListeners();
    } catch (e) {
      _setError('Failed to load access logs: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Clear all data
  void clearData() {
    _shareLinks.clear();
    _accessLogs.clear();
    _clearError();
    notifyListeners();
  }

  /// Refresh share links for current file
  Future<void> refreshShareLinks(String fileId) async {
    await loadShareLinks(fileId);
  }

  // Private helper methods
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
  }

  void _sortShareLinks() {
    _shareLinks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}