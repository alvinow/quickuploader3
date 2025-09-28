import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../models/admin_stats_model.dart';
import '../models/admin_user_model.dart';
import '../../files/models/file_model.dart';

class AdminService {
  final DioClient _dioClient;

  AdminService(this._dioClient);

  // Dashboard Stats
  Future<AdminStats> getStats() async {
    try {
      final response = await _dioClient.get('/admin/stats');

      if (response.data['success'] == true) {
        return AdminStats.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to fetch admin stats');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // User Management
  Future<AdminUsersList> getAllUsers({
    int page = 1,
    int limit = 10,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await _dioClient.get('/admin/users', queryParameters: queryParams);

      if (response.data['success'] == true) {
        return AdminUsersList.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to fetch users');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<AdminUser> getUserById(String id) async {
    try {
      final response = await _dioClient.get('/admin/users/$id');

      if (response.data['success'] == true) {
        return AdminUser.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to fetch user');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('User not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<AdminUser> createUser(CreateUserDto createUserDto) async {
    try {
      final response = await _dioClient.post('/admin/users', data: createUserDto.toJson());

      if (response.data['success'] == true) {
        return AdminUser.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to create user');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw Exception('User with this email already exists');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<AdminUser> updateUser(String id, UpdateUserDto updateUserDto) async {
    try {
      final response = await _dioClient.put('/admin/users/$id', data: updateUserDto.toJson());

      if (response.data['success'] == true) {
        return AdminUser.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to update user');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('User not found');
      }
      if (e.response?.statusCode == 409) {
        throw Exception('Email already exists');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<AdminUser> toggleUserStatus(String id) async {
    try {
      final response = await _dioClient.put('/admin/users/$id/toggle-status');

      if (response.data['success'] == true) {
        return AdminUser.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to toggle user status');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('User not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<bool> deleteUser(String id) async {
    try {
      final response = await _dioClient.delete('/admin/users/$id');

      if (response.data['success'] == true) {
        return true;
      } else {
        throw Exception(response.data['message'] ?? 'Failed to delete user');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('User not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> recalculateUserStorage(String id) async {
    try {
      final response = await _dioClient.put('/admin/users/$id/recalculate-storage');

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to recalculate user storage');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('User not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  // File Management
  Future<Map<String, dynamic>> getAllFiles({
    int page = 1,
    int limit = 10,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page.toString(),
        'limit': limit.toString(),
      };

      if (search != null && search.isNotEmpty) {
        queryParams['search'] = search;
      }

      final response = await _dioClient.get('/admin/files', queryParameters: queryParams);

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to fetch files');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> getFileById(String id) async {
    try {
      final response = await _dioClient.get('/admin/files/$id');

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to fetch file');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('File not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<bool> deleteFile(String id) async {
    try {
      final response = await _dioClient.delete('/admin/files/$id');

      if (response.data['success'] == true) {
        return true;
      } else {
        throw Exception(response.data['message'] ?? 'Failed to delete file');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('File not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  // Admin File Operations
  Future<Map<String, dynamic>> renameFile(String id, String newName) async {
    try {
      final response = await _dioClient.put('/admin/files/$id/rename', data: {
        'newName': newName,
      });

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to rename file');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('File not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> toggleFileStar(String id) async {
    try {
      final response = await _dioClient.patch('/admin/files/$id/star');

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to toggle file star status');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('File not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> moveFileToTrash(String id) async {
    try {
      final response = await _dioClient.patch('/admin/files/$id/trash');

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to move file to trash');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('File not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> restoreFileFromTrash(String id) async {
    try {
      final response = await _dioClient.patch('/admin/files/$id/restore');

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to restore file from trash');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('File not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> changeFileVisibility(String id, String visibility) async {
    try {
      final response = await _dioClient.patch('/admin/files/$id/visibility', data: {
        'visibility': visibility,
      });

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to change file visibility');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('File not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<Map<String, dynamic>> emptyTrash() async {
    try {
      final response = await _dioClient.delete('/admin/files/trash/empty');

      if (response.data['success'] == true) {
        return response.data['data'];
      } else {
        throw Exception(response.data['message'] ?? 'Failed to empty trash');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied. Admin privileges required.');
      }
      throw Exception('Network error: ${e.message}');
    }
  }

  Future<List<int>> downloadFileBytes(String fileId) async {
    try {
      final response = await _dioClient.get(
        '/upload/$fileId/download',
        options: Options(
          responseType: ResponseType.bytes,
        ),
      );

      return response.data as List<int>;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('File not found');
      }
      if (e.response?.statusCode == 403) {
        throw Exception('Access denied');
      }
      throw Exception('Download failed: ${e.message}');
    }
  }
}