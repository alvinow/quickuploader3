import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/services/secure_storage_service.dart';
import '../../../core/constants/app_constants.dart';
import '../models/user_model.dart';

class AuthService {
  final DioClient _dioClient = DioClient.instance;
  final SecureStorageService _secureStorage = SecureStorageService.instance;

  Future<AuthResponse> login(LoginRequest request, {bool rememberMe = false}) async {
    try {
      final response = await _dioClient.post(
        '${AppConstants.authEndpoint}/login',
        data: request.toJson(),
      );

      final authResponse = AuthResponse.fromJson(response.data);

      await SecureStorage.setToken(authResponse.accessToken);
      await SecureStorage.setRefreshToken(authResponse.refreshToken);
      await SecureStorage.setUserData(authResponse.user.toJson());

      // Handle remember me functionality
      if (rememberMe) {
        await _secureStorage.storeRememberMeToken(
          refreshToken: authResponse.refreshToken,
          userEmail: authResponse.user.email,
          expiration: const Duration(days: 30), // 30 days expiration
        );
        if (kDebugMode) {
          print('🔒 AuthService: Remember me token stored for ${authResponse.user.email}');
        }
      }

      return authResponse;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final response = await _dioClient.post(
        '${AppConstants.authEndpoint}/register',
        data: request.toJson(),
      );

      final authResponse = AuthResponse.fromJson(response.data);
      
      await SecureStorage.setToken(authResponse.accessToken);
      await SecureStorage.setRefreshToken(authResponse.refreshToken);
      await SecureStorage.setUserData(authResponse.user.toJson());
      
      return authResponse;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dioClient.post('${AppConstants.authEndpoint}/logout');
    } catch (e) {
      // Continue with logout even if server request fails
      // Logout request failed
    } finally {
      await SecureStorage.clearAuthData();
      // Clear remember me tokens on logout
      await _secureStorage.clearRememberMeToken();
      if (kDebugMode) {
        print('🔒 AuthService: User logged out, remember me token cleared');
      }
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      // First try to get fresh user data from server
      final response = await _dioClient.get('${AppConstants.authEndpoint}/me');
      if (response.statusCode == 200) {
        final user = User.fromJson(response.data);
        // Update local storage with fresh data
        await SecureStorage.setUserData(response.data);
        return user;
      }
    } catch (e) {
      // If server request fails, fall back to local storage
      try {
        final userData = await SecureStorage.getUserData();
        if (userData != null) {
          return User.fromJson(userData);
        }
      } catch (e) {
        // Error getting current user from local storage too
      }
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    try {
      final hasToken = await SecureStorage.hasToken();
      if (!hasToken) {
        // Check if we have a valid remember me token
        return await _checkRememberMeToken();
      }

      final response = await _dioClient.get('${AppConstants.authEndpoint}/me');
      return response.statusCode == 200;
    } catch (e) {
      await SecureStorage.clearAuthData();
      return false;
    }
  }

  Future<bool> _checkRememberMeToken() async {
    try {
      if (!await _secureStorage.hasValidRememberMeToken()) {
        return false;
      }

      final rememberMeData = await _secureStorage.getRememberMeData();
      if (rememberMeData == null) {
        return false;
      }

      // Try to refresh using the stored refresh token
      final response = await _dioClient.post(
        '${AppConstants.authEndpoint}/refresh',
        data: {'refreshToken': rememberMeData.refreshToken},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        await SecureStorage.setToken(data['accessToken']);
        await SecureStorage.setRefreshToken(data['refreshToken']);

        // Update the stored refresh token for token rotation
        await _secureStorage.updateRefreshToken(data['refreshToken']);

        // Get and store fresh user data
        final userResponse = await _dioClient.get('${AppConstants.authEndpoint}/me');
        if (userResponse.statusCode == 200) {
          await SecureStorage.setUserData(userResponse.data);
        }

        if (kDebugMode) {
          print('🔒 AuthService: Successfully restored session from remember me token');
        }

        return true;
      }
    } catch (e) {
      if (kDebugMode) {
        print('🔒 AuthService: Failed to restore session from remember me token: $e');
      }
      // Clear invalid remember me token
      await _secureStorage.clearRememberMeToken();
    }

    return false;
  }

  Future<bool> refreshToken() async {
    try {
      final refreshToken = await SecureStorage.getRefreshToken();
      if (refreshToken == null) return false;

      final response = await _dioClient.post(
        '${AppConstants.authEndpoint}/refresh',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        await SecureStorage.setToken(data['accessToken']);
        await SecureStorage.setRefreshToken(data['refreshToken']);
        return true;
      }
    } catch (e) {
      // Token refresh failed
      await SecureStorage.clearAuthData();
    }
    return false;
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final data = e.response!.data;
      
      switch (statusCode) {
        case 400:
          return data['message'] ?? 'Invalid request';
        case 401:
          return 'Invalid credentials';
        case 409:
          return 'User already exists';
        case 422:
          return 'Validation error';
        case 500:
          return 'Server error. Please try again later.';
        default:
          return data['message'] ?? 'An error occurred';
      }
    } else if (e.type == DioExceptionType.connectionTimeout) {
      return 'Connection timeout. Please check your internet connection.';
    } else if (e.type == DioExceptionType.receiveTimeout) {
      return 'Server response timeout. Please try again.';
    } else {
      return 'Network error. Please check your connection.';
    }
  }
}