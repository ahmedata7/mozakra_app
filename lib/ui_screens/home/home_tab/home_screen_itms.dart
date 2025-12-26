import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/home/ai_tabs/ai_screen.dart';
import 'package:mozakra_app/ui_screens/home/home_tab/ask_ai.dart';
import 'package:mozakra_app/ui_screens/home/home_tab/cs_department_regulation_screen.dart';
import 'package:mozakra_app/ui_screens/home/home_tab/subject_selection.dart';
import 'package:mozakra_app/ui_screens/home/home_tab/tracks_cs.dart';
import 'package:mozakra_app/services/user_service.dart';

class HomeScreenItms extends StatefulWidget {
  const HomeScreenItms({super.key});

  @override
  State<HomeScreenItms> createState() => _HomeScreenItmsState();
}

class _HomeScreenItmsState extends State<HomeScreenItms> {
  String? studentName;

  @override
  void initState() {
    super.initState();
    _loadStudentName();
  }

  Future<void> _loadStudentName() async {
    final name = await UserService.getStudentName();
    if (mounted) {
      setState(() {
        studentName = name;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Welcome section
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Hi ${studentName ?? 'there'},',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: InkWell(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AiChatApp.routeName,
                  );
                },
                child: AskAIWidget(),
              ),
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Subjects,',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20.0),

          // Subjects grid/rows (shows recently opened subjects)
          const SubjectsSection(),

          SizedBox(height: 12.0,),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Brief about CS community:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  // Adjust color depending on your page background:
                  color: Colors.white,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12.0),

          // CS Community buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                // CS Department Regulations button
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CsDepartmentRegulationScreen(),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        alignment: Alignment.center,
                        height: 70,
                        width: double.infinity,
                        color: Colors.white54,
                        child: Row(
                          children: [
                            const SizedBox(width: 16),
                            const Icon(
                              Icons.policy_outlined,
                              color: Colors.black87,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'CS Department Regulations',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.chevron_right,
                              color: Colors.black54,
                            ),
                            const SizedBox(width: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // CS Tracks button
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const TracksCsScreen(),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        alignment: Alignment.center,
                        height: 70,
                        width: double.infinity,
                        color: Colors.white54,
                        child: Row(
                          children: [
                            const SizedBox(width: 16),
                            const Icon(
                              Icons.alt_route_outlined,
                              color: Colors.black87,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'CS Tracks',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 17,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.chevron_right,
                              color: Colors.black54,
                            ),
                            const SizedBox(width: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}