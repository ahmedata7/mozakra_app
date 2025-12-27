import '../models/user_model.dart';
import 'auth_service.dart';
import 'package:dio/dio.dart';

class UserLookupService {
  static const String _baseUrl = 'https://mozakra-production.up.railway.app/api';

  late final Dio _dio;

  UserLookupService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  /// Find user by username (case-insensitive)
  Future<UserModel?> findUserByUsername(String username) async {
    try {
      // Try to get auth token for authenticated requests
      final authService = AuthService();
      final token = await authService.getToken();
      
      if (token != null) {
        _dio.options.headers['Authorization'] = 'Bearer $token';
      }

      // Search for user by username
      final response = await _dio.get('/users/search', queryParameters: {
        'username': username,
      });

      if (response.statusCode == 200 && response.data['success'] == true) {
        final userData = response.data['user'];
        return UserModel.fromJson(userData);
      }
      
      return null;
    } on DioException catch (e) {
      // If API is not available, fall back to demo users
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.unknown) {
        return _findDemoUserByUsername(username);
      }
      return null;
    } catch (e) {
      return _findDemoUserByUsername(username);
    }
  }

  /// Fallback demo users for testing when API is unavailable
  UserModel? _findDemoUserByUsername(String username) {
    final demoUsers = [
      UserModel(id: 'user1', userName: 'alice', name: 'Alice Johnson', roles: ['user']),
      UserModel(id: 'user2', userName: 'bob', name: 'Bob Smith', roles: ['user']),
      UserModel(id: 'user3', userName: 'charlie', name: 'Charlie Brown', roles: ['user']),
      UserModel(id: 'user4', userName: 'diana', name: 'Diana Prince', roles: ['user']),
      UserModel(id: 'user5', userName: 'eve', name: 'Eve Adams', roles: ['user']),
    ];
    
    for (final user in demoUsers) {
      if (user.userName.toLowerCase() == username.toLowerCase()) {
        return user;
      }
    }
    
    return null;
  }

  /// Get list of available usernames for autocomplete/suggestions
  Future<List<String>> getAvailableUsernames() async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();
      
      if (token != null) {
        _dio.options.headers['Authorization'] = 'Bearer $token';
      }

      final response = await _dio.get('/users/usernames');
      
      if (response.statusCode == 200 && response.data['success'] == true) {
        return List<String>.from(response.data['usernames'] ?? []);
      }
      
      // Fallback to demo usernames
      return ['alice', 'bob', 'charlie', 'diana', 'eve'];
    } catch (e) {
      // Fallback to demo usernames
      return ['alice', 'bob', 'charlie', 'diana', 'eve'];
    }
  }
}
