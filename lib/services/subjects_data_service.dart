import 'package:flutter/foundation.dart';
import 'package:mozakra_app/models/course_model.dart';
import 'package:mozakra_app/services/course_service.dart';

/// Centralized service for managing subjects data with caching
/// Ensures data is loaded only once and reused across the app
class SubjectsDataService {
  static final SubjectsDataService _instance = SubjectsDataService._internal();
  factory SubjectsDataService() => _instance;
  SubjectsDataService._internal();

  final CourseService _courseService = CourseService();
  
  // Cached data
  List<CourseModel>? _cachedCourses;
  bool _isLoading = false;
  String? _lastError;
  DateTime? _lastLoadTime;

  // Stream for loading state
  final List<VoidCallback> _listeners = [];

  /// Add listener for loading state changes
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
  }

  /// Remove listener
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  /// Notify all listeners
  void _notifyListeners() {
    for (final listener in _listeners) {
      listener();
    }
  }

  /// Get cached courses without triggering loading
  List<CourseModel>? get cachedCourses => _cachedCourses;

  /// Get current loading state
  bool get isLoading => _isLoading;

  /// Get last error
  String? get lastError => _lastError;

  /// Check if data is cached and fresh (within 5 minutes)
  bool get isDataFresh {
    if (_cachedCourses == null || _lastLoadTime == null) return false;
    final now = DateTime.now();
    return now.difference(_lastLoadTime!).inMinutes < 5;
  }

  /// Load courses with caching
  /// Returns cached data if available and fresh, otherwise loads fresh data
  Future<List<CourseModel>> loadCourses({bool forceRefresh = false}) async {
    // Return cached data if available and fresh (unless force refresh)
    if (!forceRefresh && isDataFresh) {
      return _cachedCourses!;
    }

    // Start loading
    _isLoading = true;
    _lastError = null;
    _notifyListeners();

    try {
      final courses = await _courseService.getAllCourses();
      
      // Cache the results
      _cachedCourses = courses;
      _lastLoadTime = DateTime.now();
      _lastError = null;
      
      return courses;
    } catch (e) {
      _lastError = e.toString().replaceAll('Exception: ', '');
      
      // If we have cached data, return it even if stale
      if (_cachedCourses != null) {
        return _cachedCourses!;
      }
      
      // Otherwise re-throw the error
      rethrow;
    } finally {
      _isLoading = false;
      _notifyListeners();
    }
  }

  /// Clear cache (useful for manual refresh)
  void clearCache() {
    _cachedCourses = null;
    _lastLoadTime = null;
    _lastError = null;
    _notifyListeners();
  }

  /// Preload data for better UX
  Future<void> preloadData() async {
    if (!isDataFresh) {
      await loadCourses();
    }
  }
}
