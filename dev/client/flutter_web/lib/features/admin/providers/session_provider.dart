import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../models/session_model.dart';
import '../../../core/network/dio_client.dart';

class SessionProvider extends ChangeNotifier {
  final DioClient _dioClient = DioClient.instance;

  List<SessionInfo> _sessions = [];
  List<SessionInfo> _userSessions = [];
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalSessions = 0;

  List<SessionInfo> get sessions => _sessions;
  List<SessionInfo> get userSessions => _userSessions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalSessions => _totalSessions;
  bool get hasError => _error != null;

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Load all active sessions
  Future<void> loadAllSessions({int page = 1}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _dioClient.get('/admin/sessions');

      if (response.data['success'] == true) {
        _sessions = (response.data['data'] as List)
            .map((json) => SessionInfo.fromJson(json))
            .toList();
        _currentPage = page;
        _totalSessions = _sessions.length;
      } else {
        _error = response.data['message'] ?? 'Failed to load sessions';
      }
    } on DioException catch (e) {
      _error = 'Network error: ${e.message}';
      print('Session loading error: $e');
    } catch (e) {
      _error = 'Error: $e';
      print('Session loading error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load sessions for a specific user
  Future<void> loadUserSessions(String userId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _dioClient.get('/admin/users/$userId/sessions');

      if (response.data['success'] == true) {
        _userSessions = (response.data['data'] as List)
            .map((json) => SessionInfo.fromJson(json))
            .toList();
      } else {
        _error = response.data['message'] ?? 'Failed to load user sessions';
      }
    } on DioException catch (e) {
      _error = 'Network error: ${e.message}';
      print('User session loading error: $e');
    } catch (e) {
      _error = 'Error: $e';
      print('User session loading error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Revoke a specific session
  Future<bool> revokeSession(String sessionId) async {
    try {
      _error = null;

      final response = await _dioClient.post('/admin/sessions/$sessionId/revoke');

      if (response.data['success'] == true) {
        // Remove the session from our lists
        _sessions.removeWhere((session) => session.id == sessionId);
        _userSessions.removeWhere((session) => session.id == sessionId);
        _totalSessions = _sessions.length;
        notifyListeners();
        return true;
      } else {
        _error = response.data['message'] ?? 'Failed to revoke session';
      }
    } on DioException catch (e) {
      _error = 'Network error: ${e.message}';
      print('Session revocation error: $e');
    } catch (e) {
      _error = 'Error: $e';
      print('Session revocation error: $e');
    }

    notifyListeners();
    return false;
  }

  // Revoke all sessions for a user
  Future<bool> revokeAllUserSessions(String userId) async {
    try {
      _error = null;

      final response = await _dioClient.post('/admin/users/$userId/sessions/revoke-all');

      if (response.data['success'] == true) {
        // Remove user sessions from our lists
        _sessions.removeWhere((session) => session.userId == userId);
        _userSessions.removeWhere((session) => session.userId == userId);
        _totalSessions = _sessions.length;
        notifyListeners();
        return true;
      } else {
        _error = response.data['message'] ?? 'Failed to revoke user sessions';
      }
    } on DioException catch (e) {
      _error = 'Network error: ${e.message}';
      print('User session revocation error: $e');
    } catch (e) {
      _error = 'Error: $e';
      print('User session revocation error: $e');
    }

    notifyListeners();
    return false;
  }

  // Refresh sessions data
  Future<void> refresh() async {
    await loadAllSessions(page: _currentPage);
  }

  // Get session count by device type
  Map<String, int> getSessionCountByDevice() {
    final counts = <String, int>{};
    for (final session in _sessions) {
      final device = session.device ?? 'Unknown';
      counts[device] = (counts[device] ?? 0) + 1;
    }
    return counts;
  }

  // Get session count by browser
  Map<String, int> getSessionCountByBrowser() {
    final counts = <String, int>{};
    for (final session in _sessions) {
      final browser = session.browser ?? 'Unknown';
      counts[browser] = (counts[browser] ?? 0) + 1;
    }
    return counts;
  }

  // Get active sessions in the last X hours
  List<SessionInfo> getRecentActiveSessions({int hours = 24}) {
    final cutoff = DateTime.now().subtract(Duration(hours: hours));
    return _sessions
        .where((session) => session.lastActivity.isAfter(cutoff))
        .toList()
      ..sort((a, b) => b.lastActivity.compareTo(a.lastActivity));
  }
}