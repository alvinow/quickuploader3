import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/admin_stats_model.dart';
import '../models/admin_user_model.dart';
import '../models/admin_file_model.dart';
import '../services/admin_service.dart';

class AdminProvider extends ChangeNotifier {
  final AdminService _adminService;
  Timer? _searchTimer;

  AdminProvider(this._adminService);

  // State variables
  AdminStats? _stats;
  List<AdminUser> _users = [];
  AdminUser? _selectedUser;
  List<AdminFile> _files = [];

  int _currentPage = 1;
  int _totalPages = 1;
  int _totalUsers = 0;
  int _usersPerPage = 10;
  String _searchQuery = '';

  int _currentFilePage = 1;
  int _totalFilePages = 1;
  int _totalFiles = 0;
  int _filesPerPage = 10;
  String _fileSearchQuery = '';
  String _fileTypeFilter = 'all';

  bool _isLoadingStats = false;
  bool _isLoadingUsers = false;
  bool _isLoadingUserDetails = false;
  bool _isCreatingUser = false;
  bool _isUpdatingUser = false;
  bool _isDeletingUser = false;
  bool _isLoadingFiles = false;

  String? _error;

  // Getters
  AdminStats? get stats => _stats;
  List<AdminUser> get users => _users;
  AdminUser? get selectedUser => _selectedUser;
  List<AdminFile> get files => _files;

  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalUsers => _totalUsers;
  int get usersPerPage => _usersPerPage;
  String get searchQuery => _searchQuery;

  int get currentFilePage => _currentFilePage;
  int get totalFilePages => _totalFilePages;
  int get totalFiles => _totalFiles;
  int get filesPerPage => _filesPerPage;
  String get fileSearchQuery => _fileSearchQuery;
  String get fileTypeFilter => _fileTypeFilter;

  bool get isLoadingStats => _isLoadingStats;
  bool get isLoadingUsers => _isLoadingUsers;
  bool get isLoadingUserDetails => _isLoadingUserDetails;
  bool get isCreatingUser => _isCreatingUser;
  bool get isUpdatingUser => _isUpdatingUser;
  bool get isDeletingUser => _isDeletingUser;
  bool get isLoadingFiles => _isLoadingFiles;
  bool get hasError => _error != null;
  String? get error => _error;

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Load dashboard stats
  Future<void> loadStats() async {
    _isLoadingStats = true;
    _error = null;
    notifyListeners();

    try {
      _stats = await _adminService.getStats();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  // Load users with pagination and search
  Future<void> loadUsers({int page = 1, String search = ''}) async {
    _isLoadingUsers = true;
    _error = null;
    _currentPage = page;
    _searchQuery = search;
    notifyListeners();

    try {
      final result = await _adminService.getAllUsers(
        page: page,
        limit: _usersPerPage,
        search: search.isNotEmpty ? search : null,
      );

      _users = result.users;
      _totalPages = result.totalPages;
      _totalUsers = result.total;
    } catch (e) {
      _error = e.toString();
      _users = [];
    } finally {
      _isLoadingUsers = false;
      notifyListeners();
    }
  }

  // Load more users for infinite scroll
  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMoreUsers => _currentPage < _totalPages;

  // Load more files for infinite scroll
  bool _isLoadingMoreFiles = false;
  bool get isLoadingMoreFiles => _isLoadingMoreFiles;
  bool get hasMoreFiles => _currentFilePage < _totalFilePages;

  Future<void> loadMoreUsers() async {
    if (_isLoadingMore || !hasMoreUsers) return;

    _isLoadingMore = true;
    _error = null;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final result = await _adminService.getAllUsers(
        page: nextPage,
        limit: _usersPerPage,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
      );

      _users.addAll(result.users);
      _currentPage = nextPage;
      _totalPages = result.totalPages;
      _totalUsers = result.total;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // Load user details
  Future<void> loadUserDetails(String userId) async {
    _isLoadingUserDetails = true;
    _error = null;
    notifyListeners();

    try {
      _selectedUser = await _adminService.getUserById(userId);
    } catch (e) {
      _error = e.toString();
      _selectedUser = null;
    } finally {
      _isLoadingUserDetails = false;
      notifyListeners();
    }
  }

  // Create new user
  Future<bool> createUser(CreateUserDto createUserDto) async {
    _isCreatingUser = true;
    _error = null;
    notifyListeners();

    try {
      final newUser = await _adminService.createUser(createUserDto);

      // Add to current users list if on first page
      if (_currentPage == 1) {
        _users.insert(0, newUser);
        notifyListeners();
      }

      // Refresh stats
      loadStats();

      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isCreatingUser = false;
      notifyListeners();
    }
  }

  // Update user
  Future<bool> updateUser(String userId, UpdateUserDto updateUserDto) async {
    _isUpdatingUser = true;
    _error = null;
    notifyListeners();

    try {
      final updatedUser = await _adminService.updateUser(userId, updateUserDto);

      // Update in users list
      final index = _users.indexWhere((user) => user.id == userId);
      if (index != -1) {
        _users[index] = updatedUser;
      }

      // Update selected user if it's the same
      if (_selectedUser?.id == userId) {
        _selectedUser = updatedUser;
      }

      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isUpdatingUser = false;
      notifyListeners();
    }
  }

  // Toggle user status
  Future<bool> toggleUserStatus(String userId) async {
    _error = null;

    try {
      final updatedUser = await _adminService.toggleUserStatus(userId);

      // Update in users list
      final index = _users.indexWhere((user) => user.id == userId);
      if (index != -1) {
        _users[index] = updatedUser;
      }

      // Update selected user if it's the same
      if (_selectedUser?.id == userId) {
        _selectedUser = updatedUser;
      }

      // Refresh stats
      loadStats();

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete user
  Future<bool> deleteUser(String userId) async {
    _isDeletingUser = true;
    _error = null;
    notifyListeners();

    try {
      await _adminService.deleteUser(userId);

      // Remove from users list
      _users.removeWhere((user) => user.id == userId);

      // Clear selected user if it was deleted
      if (_selectedUser?.id == userId) {
        _selectedUser = null;
      }

      // Refresh stats
      loadStats();

      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isDeletingUser = false;
      notifyListeners();
    }
  }

  // Recalculate user storage
  Future<bool> recalculateUserStorage(String userId) async {
    _error = null;

    try {
      final result = await _adminService.recalculateUserStorage(userId);
      final newStorageUsed = result['storageUsed'] ?? 0;

      // Update in users list
      final index = _users.indexWhere((user) => user.id == userId);
      if (index != -1) {
        final updatedUser = AdminUser(
          id: _users[index].id,
          email: _users[index].email,
          firstName: _users[index].firstName,
          lastName: _users[index].lastName,
          role: _users[index].role,
          status: _users[index].status,
          storageUsed: newStorageUsed,
          storageLimit: _users[index].storageLimit,
          createdAt: _users[index].createdAt,
          updatedAt: DateTime.now(),
        );
        _users[index] = updatedUser;
      }

      // Update selected user if it's the same
      if (_selectedUser?.id == userId) {
        _selectedUser = AdminUser(
          id: _selectedUser!.id,
          email: _selectedUser!.email,
          firstName: _selectedUser!.firstName,
          lastName: _selectedUser!.lastName,
          role: _selectedUser!.role,
          status: _selectedUser!.status,
          storageUsed: newStorageUsed,
          storageLimit: _selectedUser!.storageLimit,
          createdAt: _selectedUser!.createdAt,
          updatedAt: DateTime.now(),
        );
      }

      // Refresh stats
      loadStats();

      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Search users
  void searchUsers(String query) {
    loadUsers(page: 1, search: query);
  }

  // Debounced auto search
  void autoSearchUsers(String query) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 500), () {
      searchUsers(query);
    });
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    loadUsers(page: 1, search: '');
  }

  // Change page
  void changePage(int page) {
    loadUsers(page: page, search: _searchQuery);
  }

  // Refresh current data
  Future<void> refresh() async {
    await Future.wait([
      loadStats(),
      loadUsers(page: _currentPage, search: _searchQuery),
      loadFiles(page: _currentFilePage, search: _fileSearchQuery),
    ]);
  }

  // Clear selected user
  void clearSelectedUser() {
    _selectedUser = null;
    notifyListeners();
  }

  // File Management Methods

  // Load files
  Future<void> loadFiles({int page = 1, String search = ''}) async {
    _isLoadingFiles = true;
    _error = null;
    _currentFilePage = page;
    _fileSearchQuery = search;
    notifyListeners();

    try {
      final result = await _adminService.getAllFiles(
        page: page,
        limit: _filesPerPage,
        search: search.isNotEmpty ? search : null,
      );

      _files = (result['files'] as List)
          .map((json) => AdminFile.fromJson(json))
          .toList();
      _totalFiles = result['total'] ?? 0;
      _totalFilePages = result['totalPages'] ?? 1;
      _currentFilePage = result['page'] ?? page;
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingFiles = false;
      notifyListeners();
    }
  }

  // Load more files for infinite scroll
  Future<void> loadMoreFiles() async {
    if (_isLoadingMoreFiles || !hasMoreFiles) return;

    _isLoadingMoreFiles = true;
    _error = null;
    notifyListeners();

    try {
      final nextPage = _currentFilePage + 1;
      final result = await _adminService.getAllFiles(
        page: nextPage,
        limit: _filesPerPage,
        search: _fileSearchQuery.isNotEmpty ? _fileSearchQuery : null,
      );

      final newFiles = (result['files'] as List)
          .map((json) => AdminFile.fromJson(json))
          .toList();

      _files.addAll(newFiles);
      _currentFilePage = nextPage;
      _totalFilePages = result['totalPages'] ?? 1;
      _totalFiles = result['total'] ?? 0;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoadingMoreFiles = false;
      notifyListeners();
    }
  }

  // Search files
  void searchFiles(String query) {
    _fileSearchQuery = query;
    loadFiles(page: 1, search: query);
  }

  // Debounced auto search for files
  Timer? _fileSearchTimer;
  void autoSearchFiles(String query) {
    _fileSearchTimer?.cancel();
    _fileSearchTimer = Timer(const Duration(milliseconds: 500), () {
      searchFiles(query);
    });
  }

  // Clear file search
  void clearFileSearch() {
    _fileSearchQuery = '';
    loadFiles(page: 1, search: '');
  }

  // Filter files by type
  void filterFilesByType(String type) {
    _fileTypeFilter = type;
    // Note: This would need backend support for type filtering
    // For now, just refresh the list
    loadFiles(page: 1, search: _fileSearchQuery);
  }

  // Change file page
  void changeFilePage(int page) {
    loadFiles(page: page, search: _fileSearchQuery);
  }

  // Download file
  Future<bool> downloadFile(String fileId) async {
    try {
      // In a real implementation, this would handle file download
      // For now, just return success
      return true;
    } catch (e) {
      return false;
    }
  }

  // Delete file
  Future<bool> deleteFile(String fileId) async {
    try {
      final success = await _adminService.deleteFile(fileId);
      if (success) {
        // Refresh the current page
        await loadFiles(page: _currentFilePage, search: _fileSearchQuery);
      }
      return success;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _fileSearchTimer?.cancel();
    super.dispose();
  }
}