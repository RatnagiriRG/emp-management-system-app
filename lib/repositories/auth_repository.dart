import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';

import '../models/auth_response.dart';
import '../models/user.dart';
import '../services/dio_service.dart';
import '../utils/constants.dart';

class AuthRepository {
  final Dio _dio = DioService().dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  // Login
  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.login,
        data: request.toJson(),
      );

      final authResponse = AuthResponse.fromJson(response.data);

      if (authResponse.success && authResponse.data != null) {
        // Store tokens and user data
        await _storeAuthData(authResponse.data!);
      }

      return authResponse;
    } on DioException catch (e) {
      if (e.response?.data != null) {
        return AuthResponse.fromJson(e.response!.data);
      }
      throw Exception(e.message ?? 'Login failed');
    }
  }

  // Register
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final response = await _dio.post(
        ApiConstants.register,
        data: request.toJson(),
      );

      final authResponse = AuthResponse.fromJson(response.data);

      if (authResponse.success && authResponse.data != null) {
        // Store tokens and user data
        await _storeAuthData(authResponse.data!);
      }

      return authResponse;
    } on DioException catch (e) {
      if (e.response?.data != null) {
        return AuthResponse.fromJson(e.response!.data);
      }
      throw Exception(e.message ?? 'Registration failed');
    }
  }

  // Logout
  Future<bool> logout() async {
    try {
      await _dio.post(ApiConstants.logout);
      await _clearAuthData();
      return true;
    } catch (e) {
      // Clear local data even if server logout fails
      await _clearAuthData();
      return true;
    }
  }

  // Get profile
  Future<User?> getProfile() async {
    try {
      final response = await _dio.get(ApiConstants.profile);
      if (response.data['success'] == true) {
        return User.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Update profile
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _dio.put(ApiConstants.profile, data: data);
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  // Change password
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.changePassword,
        data: {'currentPassword': currentPassword, 'newPassword': newPassword},
      );
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  // Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await _storage.read(key: ApiConstants.accessTokenKey);
    if (token == null || token.isEmpty) return false;

    try {
      final response = await _dio.get(ApiConstants.verify);
      return response.data['success'] == true;
    } catch (e) {
      return false;
    }
  }

  // Get stored user data
  Future<User?> getStoredUser() async {
    try {
      final userData = await _storage.read(key: ApiConstants.userDataKey);
      if (userData != null) {
        return User.fromJson(json.decode(userData));
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Store authentication data
  Future<void> _storeAuthData(AuthData authData) async {
    await _storage.write(
      key: ApiConstants.accessTokenKey,
      value: authData.accessToken,
    );
    await _storage.write(
      key: ApiConstants.userDataKey,
      value: json.encode(authData.user.toJson()),
    );
  }

  // Clear authentication data
  Future<void> _clearAuthData() async {
    await _storage.delete(key: ApiConstants.accessTokenKey);
    await _storage.delete(key: ApiConstants.refreshTokenKey);
    await _storage.delete(key: ApiConstants.userDataKey);
  }
}
