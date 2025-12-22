import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/home/bottom_items.dart';
import 'package:mozakra_app/models/course_model.dart';
import 'package:mozakra_app/services/course_service.dart';
import 'package:mozakra_app/ui_screens/show_pdf_screen/show_pdf_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SubjectsSection extends StatefulWidget {
  const SubjectsSection({super.key});

  @override
  State<SubjectsSection> createState() => _SubjectsSectionState();
}

class _SubjectsSectionState extends State<SubjectsSection> {
  static const String _recentSubjectsKey = 'recent_subjects';
  final CourseService _courseService = CourseService();

  List<CourseModel> _allCourses = [];
  List<CourseModel> displayedSubjects = [];
  bool _isLoading = true;

  CourseModel? _findCourseByIdOrName(List<CourseModel> courses, String value) {
    for (final c in courses) {
      if (c.id == value) return c;
    }
    for (final c in courses) {
      if (c.courseName == value) return c;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadRecentSubjects();
  }

  Future<void> _loadRecentSubjects() async {
    setState(() {
      _isLoading = true;
    });

    List<CourseModel> courses = [];
    try {
      courses = await _courseService.getAllCourses();
    } catch (e) {
      courses = [];
    }

    final prefs = await SharedPreferences.getInstance();
    final recentJson = prefs.getString(_recentSubjectsKey);

    List<String> recentSubjects = [];
    if (recentJson != null) {
      try {
        recentSubjects = List<String>.from(json.decode(recentJson));
      } catch (e) {
        debugPrint('Error loading recent subjects: $e');
      }
    }

    // Migration: older app versions may have stored courseName instead of courseId.
    // Resolve entries to real course IDs and persist back.
    final resolvedIds = <String>[];
    for (final entry in recentSubjects) {
      final course = _findCourseByIdOrName(courses, entry);
      if (course != null) {
        resolvedIds.add(course.id);
      }
    }
    recentSubjects = resolvedIds;
    await prefs.setString(_recentSubjectsKey, json.encode(recentSubjects));

    final List<CourseModel> recentCourses = recentSubjects
        .map((id) => courses.where((c) => c.id == id).toList())
        .expand((x) => x)
        .toList();

    final List<CourseModel> fallbackCourses = courses
        .where((c) => !recentSubjects.contains(c.id))
        .toList();

    final subjectsToShow = <CourseModel>[
      ...recentCourses,
      ...fallbackCourses,
    ].take(4).toList();

    if (!mounted) return;
    setState(() {
      _allCourses = courses;
      displayedSubjects = subjectsToShow;
      _isLoading = false;
    });
  }

  Future<void> _onSubjectTap(CourseModel course) async {
    // Save to recently opened
    final prefs = await SharedPreferences.getInstance();
    final recentJson = prefs.getString(_recentSubjectsKey);

    List<String> recentSubjects = [];
    if (recentJson != null) {
      try {
        recentSubjects = List<String>.from(json.decode(recentJson));
      } catch (e) {
        debugPrint('Error loading recent subjects: $e');
      }
    }

    // Remove if already exists, then add to front
    recentSubjects.remove(course.id);
    recentSubjects.insert(0, course.id);

    // Keep only last 4
    recentSubjects = recentSubjects.take(4).toList();

    await prefs.setString(_recentSubjectsKey, json.encode(recentSubjects));

    // Update displayed subjects
    setState(() {
      final recentCourses = recentSubjects
          .map((id) => _allCourses.where((c) => c.id == id).toList())
          .expand((x) => x)
          .toList();

      final fallbackCourses = _allCourses
          .where((c) => !recentSubjects.contains(c.id))
          .toList();

      displayedSubjects = <CourseModel>[
        ...recentCourses,
        ...fallbackCourses,
      ].take(4).toList();
    });

    // Navigate to PDF screen
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ShowPdfScreen(
          pdfUrl: course.pdfUrl,
          courseName: course.courseName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Gradient colors matching AI screen subject cards
    final gradients = [
      [const Color(0xFF495ECA), const Color(0xFF8A4BD3)],
      [const Color(0xFF66BB6A), const Color(0xFF26C6DA)],
      [const Color(0xFFF48FB1), const Color(0xFF9575CD)],
      [const Color(0xFFFFE082), const Color(0xFFFFB74D)],
    ];

    if (_isLoading) {
      return const SizedBox(
        height: 140,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final subjectsToShow = displayedSubjects;

    if (subjectsToShow.isEmpty) {
      return const SizedBox(
        height: 140,
        child: Center(
          child: Text(
            'No subjects available',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            if (subjectsToShow.isNotEmpty)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: 10.0,
                    left: 18,
                    bottom: 10,
                  ),
                  child: BottomItems(
                    title: subjectsToShow[0].courseName,
                    on_click: () => _onSubjectTap(subjectsToShow[0]),
                    gradientColors: gradients[0 % gradients.length],
                  ),
                ),
              ),
            if (subjectsToShow.length > 1)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(
                    right: 18,
                    left: 5,
                    bottom: 10,
                  ),
                  child: BottomItems(
                    title: subjectsToShow[1].courseName,
                    on_click: () => _onSubjectTap(subjectsToShow[1]),
                    gradientColors: gradients[1 % gradients.length],
                  ),
                ),
              ),
          ],
        ),
        if (subjectsToShow.length > 2)
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 10.0, left: 18, top: 5),
                  child: BottomItems(
                    title: subjectsToShow[2].courseName,
                    on_click: () => _onSubjectTap(subjectsToShow[2]),
                    gradientColors: gradients[2 % gradients.length],
                  ),
                ),
              ),
              if (subjectsToShow.length > 3)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 18, left: 5, top: 5),
                    child: BottomItems(
                      title: subjectsToShow[3].courseName,
                      on_click: () => _onSubjectTap(subjectsToShow[3]),
                      gradientColors: gradients[3 % gradients.length],
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
