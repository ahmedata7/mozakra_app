import 'package:flutter/material.dart';
import 'package:mozakra_app/models/course_model.dart';
import 'package:mozakra_app/ui_screens/home/subjects_tabs/subject_loading.dart';
import 'package:mozakra_app/ui_screens/show_pdf_screen/show_pdf_screen.dart';
import 'package:mozakra_app/services/subjects_data_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SubjectsScreen extends StatefulWidget {
  static const String routeName = "subjects-screen";
  static const String _recentSubjectsKey = 'recent_subjects';

  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  static const String _recentSubjectsKey = 'recent_subjects';
  final SubjectsDataService _dataService = SubjectsDataService();
  List<CourseModel> _courses = [];
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _dataService.addListener(_onDataServiceChanged);
    _loadData();
  }

  @override
  void dispose() {
    _dataService.removeListener(_onDataServiceChanged);
    super.dispose();
  }

  void _onDataServiceChanged() {
    if (mounted) {
      setState(() {
        _isLoading = _dataService.isLoading;
        _errorMessage = _dataService.lastError;
        if (_dataService.cachedCourses != null) {
          _courses = _dataService.cachedCourses!;
        }
      });
    }
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final courses = await _dataService.loadCourses();
      if (mounted) {
        setState(() {
          _courses = courses;
          _isLoading = false;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _refreshData() async {
    await _dataService.loadCourses(forceRefresh: true);
  }

  Future<void> _saveRecentSubject(String courseId) async {
    final prefs = await SharedPreferences.getInstance();
    final recentJson = prefs.getString(SubjectsScreen._recentSubjectsKey);

    List<String> recentSubjects = [];
    if (recentJson != null) {
      try {
        recentSubjects = List<String>.from(json.decode(recentJson));
      } catch (e) {
        debugPrint('Error loading recent subjects: $e');
      }
    }

    // Remove if already exists, then add to front
    recentSubjects.remove(courseId);
    recentSubjects.insert(0, courseId);

    // Keep only last 4
    recentSubjects = recentSubjects.take(4).toList();

    await prefs.setString(
      SubjectsScreen._recentSubjectsKey,
      json.encode(recentSubjects),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 10),
        Expanded(
          child: _buildContent(),
        ),
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return SubjectsLoading();

    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _refreshData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_courses.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.book_outlined,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              const Text(
                'No courses available',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Check back later for new courses',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _refreshData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: const Text('Refresh'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      itemCount: _courses.length,
      itemBuilder: (context, index) {
        final course = _courses[index];
        return Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 4.0,
            horizontal: 20.0,
          ),
          child: InkWell(
            onTap: () async {
              await _saveRecentSubject(course.id);
              
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShowPdfScreen(
                    pdfUrl: course.pdfUrl,
                    courseName: course.courseName,
                  ),
                ),
              );
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                alignment: Alignment.center,
                height: 80,
                color: Colors.white54,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      course.courseName,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Icon(
                      Icons.menu_book,
                      color: Colors.black54,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
