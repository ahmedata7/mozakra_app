import 'package:flutter/material.dart';
import 'package:mozakra_app/models/course_model.dart';
import 'package:mozakra_app/ui_screens/show_pdf_screen/show_pdf_screen.dart';
import 'package:mozakra_app/services/subjects_data_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:app_settings/app_settings.dart';
import 'dart:convert';
import 'dart:io';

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
  final Set<String> _downloadingCourseIds = <String>{};
  final Map<String, String> _downloadStatus = <String, String>{};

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

  Future<void> _downloadPdf(CourseModel course) async {
    if (course.pdfUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No PDF URL available for this course.')),
      );
      return;
    }

    // Check storage permission first
    final storagePermission = await Permission.storage.status;
    if (!storagePermission.isGranted) {
      _showPermissionDialog(course);
      return;
    }

    // Proceed with download
    _performDownload(course);
  }

  void _showPermissionDialog(CourseModel course) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Storage Permission Required'),
          content: const Text(
            'This app needs access to your device storage to download and save PDF files. '
            'Without this permission, you won\'t be able to download course materials for offline access.',
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                // Request permission
                final result = await Permission.storage.request();
                if (result.isGranted) {
                  _performDownload(course);
                } else if (result.isPermanentlyDenied) {
                  _showPermanentlyDeniedDialog(course);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Permission denied. Cannot download file.'),
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              },
              child: const Text('Grant Permission'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _showSettingsDialog(course);
              },
              child: const Text('Go to Settings'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _showPermanentlyDeniedDialog(CourseModel course) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permission Permanently Denied'),
          content: const Text(
            'Storage permission was permanently denied. You must enable it in app settings '
            'to download files. Would you like to open app settings now?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                AppSettings.openAppSettings(type: AppSettingsType.settings);
              },
              child: const Text('Open Settings'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  void _showSettingsDialog(CourseModel course) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Open App Settings'),
          content: const Text(
            'To grant storage permission, you need to open the app settings and enable it manually. '
            'Would you like to open settings now?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                AppSettings.openAppSettings(type: AppSettingsType.settings);
                // Show a message to user about returning to app after granting permission
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please grant storage permission in settings, then return to try again.'),
                    duration: Duration(seconds: 5),
                  ),
                );
              },
              child: const Text('Open Settings'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performDownload(CourseModel course) async {
    setState(() {
      _downloadingCourseIds.add(course.id);
      _downloadStatus.remove(course.id);
    });

    try {
      final dio = Dio();
      // Use getApplicationDocumentsDirectory for persistent storage
      final dir = await getApplicationDocumentsDirectory();
      final downloadsDir = Directory('${dir.path}/Downloads');
      
      // Create downloads directory if it doesn't exist
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }
      
      final fileName = '${course.courseName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}.pdf';
      final savePath = '${downloadsDir.path}/$fileName';

      // Check if file already exists
      final file = File(savePath);
      if (await file.exists()) {
        if (mounted) {
          setState(() {
            _downloadingCourseIds.remove(course.id);
            _downloadStatus[course.id] = 'Already exists';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('File already exists: $fileName')),
          );
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) {
              setState(() {
                _downloadStatus.remove(course.id);
              });
            }
          });
        }
        return;
      }

      await dio.download(
        course.pdfUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total == -1) return;
          final progress = (received / total * 100).toStringAsFixed(0);
          setState(() {
            _downloadStatus[course.id] = 'Downloading $progress%';
          });
        },
        options: Options(
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        ),
      );

      // Verify file was downloaded successfully
      final downloadedFile = File(savePath);
      if (!await downloadedFile.exists() || await downloadedFile.length() == 0) {
        throw Exception('Download failed - file is empty or missing');
      }

      if (mounted) {
        setState(() {
          _downloadingCourseIds.remove(course.id);
          _downloadStatus[course.id] = 'Downloaded';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded: $fileName'),
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'View',
              onPressed: () {
                // Could implement file viewer here
              },
            ),
          ),
        );
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _downloadStatus.remove(course.id);
            });
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloadingCourseIds.remove(course.id);
          _downloadStatus[course.id] = 'Failed';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Download failed: ${e.toString()}'),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () => _downloadPdf(course),
            ),
          ),
        );
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _downloadStatus.remove(course.id);
            });
          }
        });
      }
    }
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
      return const Center(
        child: CircularProgressIndicator(),
      );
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
          child: Row(
            children: [
              Expanded(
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
                      height: 60,
                      color: Colors.white54,
                      child: Text(
                        course.courseName,
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _downloadingCourseIds.contains(course.id)
                  ? Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.blue,
                            ),
                          ),
                        ),
                      ),
                    )
                  : GestureDetector(
                      onTap: () => _downloadPdf(course),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(
                          Icons.download,
                          color: Colors.blue,
                          size: 24,
                        ),
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }
}
