import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class RecentSubjectsService {
  static const String _recentSubjectsKey = 'recent_subjects';
  static const int _maxRecentSubjects = 4;

  /// Get recent subjects from storage
  Future<List<String>> getRecentSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    final recentJson = prefs.getString(_recentSubjectsKey);

    if (recentJson == null) {
      return [];
    }

    try {
      return List<String>.from(json.decode(recentJson));
    } catch (e) {
      return [];
    }
  }

  /// Save a subject to recent subjects
  Future<void> saveRecentSubject(String subject) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> recentSubjects = await getRecentSubjects();

    // Remove if already exists, then add to front
    recentSubjects.remove(subject);
    recentSubjects.insert(0, subject);

    // Keep only last N subjects
    recentSubjects = recentSubjects.take(_maxRecentSubjects).toList();

    await prefs.setString(
      _recentSubjectsKey,
      json.encode(recentSubjects),
    );
  }

  /// Clear recent subjects
  Future<void> clearRecentSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentSubjectsKey);
  }
}

