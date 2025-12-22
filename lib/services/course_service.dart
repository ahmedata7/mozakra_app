import 'package:dio/dio.dart';
import 'package:mozakra_app/models/course_model.dart';

class CourseService {
  static const String _baseUrl = 'https://mozakra-production.up.railway.app/api';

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

  /// Get all courses from the API
  Future<List<CourseModel>> getAllCourses() async {
    try {
      final response = await _dio.get('/course');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is! Map<String, dynamic>) {
          throw Exception('Invalid response format');
        }

        final coursesList = data['courses'];
        if (coursesList is! List) return <CourseModel>[];

        return coursesList
            .map((course) => CourseModel.fromJson(
                  Map<String, dynamic>.from(course as Map),
                ))
            .toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          message: 'Failed to fetch courses with status code: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('An unexpected error occurred: $e');
    }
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
          return Exception('No internet connection. Please check your network.');
        }
        return Exception('Network error: ${error.message}');

      default:
        return Exception('An error occurred: ${error.message}');
    }
  }
}

