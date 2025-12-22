import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/account_icon_botton/account_icon_widget.dart';
import 'package:mozakra_app/ui_screens/home/buttom_nav_items.dart';
import 'package:mozakra_app/ui_screens/home/home_tab/home_screen_itms.dart';
import 'package:mozakra_app/ui_screens/home/subjects_tabs/subjects_screen.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = "home-screen";

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int selectedIndex = 0;
  late final List<Widget> tabs;
  late final AnimationController _titleController;
  late final Animation<double> _titleProgress;
  static const String _titleText = 'Mozakra App';

  @override
  void initState() {
    super.initState();
    tabs = [HomeScreenItms(), SubjectsScreen()];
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

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.center,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF666BE0), Color(0xFFD5CECE)],
        ),
      ),
      child: Scaffold(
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
              const AccountIconWidget(size: 40),
            ],
          ),
          backgroundColor: Colors.transparent,
        ),
        backgroundColor: Colors.transparent,
        body: tabs[selectedIndex],

        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(30),
            child: BottomNavigationBar(
              onTap: (index) {
                setState(() {
                  selectedIndex = index;
                });
              },
              currentIndex: selectedIndex,
              items: [
                BottomNavItem('Home', 'assets/images/home_ic.png'),
                BottomNavItem('Subjects', 'assets/images/subjects_ic.png'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
