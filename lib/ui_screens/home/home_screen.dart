import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/account_icon_botton/account_icon_widget.dart';
import 'package:mozakra_app/ui_screens/home/buttom_nav_items.dart';
import 'package:mozakra_app/ui_screens/home/home_tab/home_screen_itms.dart';
import 'package:mozakra_app/ui_screens/home/subjects_tabs/subjects_screen.dart';
import 'package:mozakra_app/ui_screens/video_courses_tab/video_courses_screen.dart';
import 'package:mozakra_app/ui_screens/notes/notes_screen.dart';
import 'package:mozakra_app/services/subjects_data_service.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = "home-screen";

  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final SubjectsDataService _subjectsDataService = SubjectsDataService();
  int _selectedIndex = 0;
  bool _isNavigatingToSubjects = false;
  late List<Widget> tabs;
  late AnimationController _titleController;
  late Animation<double> _titleProgress;

  static const String _titleText = 'Mozakra App';
  static const Color _homeGradientStartColor = Color(0xFF666BE0);
  static const Color _homeGradientEndColor = Color(0xFFD5CECE);

  @override
  void initState() {
    super.initState();
    
    // Initialize tabs (but don't load data yet)
    _updateTabs();
    
    // Preload subjects data in background
    _preloadSubjectsData();
    
    _titleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    _titleProgress = CurvedAnimation(
      parent: _titleController,
      curve: Curves.easeInOut,
    );

    _titleController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Small pause before retyping
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) _titleController.forward(from: 0);
        });
      }
    });

    _titleController.forward();
  }

  void _updateTabs() {
    tabs = [
      HomeScreenItms(),
      SubjectsScreen(),
      VideoCoursesScreen(),
      NotesScreen(),
    ];
  }

  Future<void> _preloadSubjectsData() async {
    // Preload data silently in background
    try {
      await _subjectsDataService.preloadData();
    } catch (e) {
      // Silent preload - don't show errors to user
      debugPrint('Preload failed: $e');
    }
  }

  
  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _onItemTapped(int index) async {
    if (index == 1) { // Subjects tab
      // Show loading during navigation to Subjects
      setState(() {
        _isNavigatingToSubjects = true;
      });
      
      // Ensure data is loaded
      try {
        await _subjectsDataService.loadCourses();
      } catch (e) {
        // Navigation will continue, SubjectsScreen will handle the error
      }
      
      // Navigate after ensuring data is available
      setState(() {
        _selectedIndex = index;
        _isNavigatingToSubjects = false;
      });
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.center,
          end: Alignment.bottomCenter,
          colors: [_homeGradientStartColor, _homeGradientEndColor],
        ),
      ),
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AnimatedBuilder(
                animation: _titleProgress,
                builder: (context, child) {
                  final currentChars = math.min(
                    _titleText.length,
                    (_titleProgress.value * _titleText.length).ceil(),
                  );
                  final visibleText =
                  currentChars == 0 ? '' : _titleText.substring(0, currentChars);
                  return Text(
                    visibleText,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  );
                },
              ),
              Row(
                children: [
                  const AccountIconWidget(size: 40),
                ],
              ),
            ],
          ),
          backgroundColor: Colors.transparent,
        ),
        backgroundColor: Colors.transparent,
        body: _isNavigatingToSubjects
            ? const Center(child: CircularProgressIndicator())
            : IndexedStack(
          index: _selectedIndex,
          children: tabs,
        ),

        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(30),
            child: BottomNavigationBar(
              onTap: _onItemTapped,
              currentIndex: _selectedIndex,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.white,
              selectedItemColor: _homeGradientStartColor,
              unselectedItemColor: _homeGradientStartColor.withAlpha(150),
              items: [
                BottomNavItem('Home', 'assets/images/home_ic.png'),
                BottomNavItem('Subjects', 'assets/images/subjects_ic.png'),
                BottomNavItem.icon('Content', Icons.video_library_outlined),
                BottomNavItem.icon('Notes', Icons.note_alt_outlined),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

