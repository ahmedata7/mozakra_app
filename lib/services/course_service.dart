import 'package:dio/dio.dart';
import 'package:mozakra_app/models/course_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CourseService {
  static const String _baseUrl =
      'https://mozakra-production.up.railway.app/api';

  late final Dio _dio;

  CourseService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': '*/*'},
      ),
    );
  }

  /// Get a course by its [id]
  Future<CourseModel> getCourseById(String id) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('Not authenticated. Please login again.');
      }

      final response = await _dio.get(
        '/course/$id',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return CourseModel.fromJson(response.data as Map<String, dynamic>);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message:
              'Failed to fetch course with status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Get all courses from the API
  Future<List<CourseModel>> getAllCourses() async {
    try {
      final response = await _dio.get('/course');

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final coursesList = data['courses'] as List<dynamic>;
        return coursesList
            .map(
              (course) => CourseModel.fromJson(course as Map<String, dynamic>),
            )
            .toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message:
              'Failed to fetch courses with status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
  }

  /// Get course brief/summary by course [id]
  Future<String> getCourseBrief(String id) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('Not authenticated. Please login again.');
      }

      final response = await _dio.get(
        '/course/$id/brief',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return data['brief'] as String? ?? data['summary'] as String? ?? '';
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else if (response.statusCode == 404) {
        // If endpoint doesn't exist yet, return empty string
        return '';
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message:
              'Failed to fetch brief with status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      // If endpoint doesn't exist, return empty string instead of throwing
      if (e.response?.statusCode == 404) {
        return '';
      }
      throw _handleDioError(e);
    } catch (e) {
      // Return empty string if API is not ready yet
      return '';
    }
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// Handle Dio errors and provide user-friendly messages
  Exception _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception(
          'Connection timeout. Please check your internet connection.',
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 400) {
          return Exception('Invalid request. Please try again.');
        } else if (statusCode == 401) {
          return Exception('Unauthorized. Please login again.');
        } else if (statusCode == 500) {
          return Exception('Server error. Please try again later.');
        } else {
          return Exception('Request failed with status code: $statusCode');
        }

      case DioExceptionType.cancel:
        return Exception('Request was cancelled.');

      case DioExceptionType.unknown:
        if (error.message?.contains('SocketException') == true ||
            error.message?.contains('Network is unreachable') == true) {
          return Exception(
            'No internet connection. Please check your network.',
          );
        }
        return Exception('Network error: ${error.message}');

      default:
        return Exception('An error occurred: ${error.message}');
    }
  }
}

