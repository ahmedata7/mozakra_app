import 'dart:math';

import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/home/ai_tabs/ai_screen.dart';
import 'package:mozakra_app/ui_screens/home/home_tab/asked_question.dart';
import 'package:mozakra_app/ui_screens/home/home_tab/subject_selection.dart';
import 'package:mozakra_app/services/user_service.dart';

class HomeScreenItms extends StatefulWidget {
  const HomeScreenItms({super.key});

  @override
  State<HomeScreenItms> createState() => _HomeScreenItmsState();
}

class _HomeScreenItmsState extends State<HomeScreenItms> {
  /// All available questions (could later come from API / repository)
  static const List<String> allQuestions = [
    'What is the capital of France?',
    'Solve: 2x + 5 = 15',
    'What is the chemical formula for water?',
    'Who wrote "Romeo and Juliet"?',
    'What is the square root of 64?',
    'What is the largest planet in our solar system?',
    'What is the formula for the area of a circle?',
    'Who discovered gravity?',
    'What is the speed of light?',
    'What is the capital of Japan?',
  ];

  /// Selected random questions (immutable after initialization)
  late final List<String> randomQuestions;
  String? studentName;

  @override
  void initState() {
    super.initState();
    randomQuestions = generateRandomQuestions(
      allQuestions: allQuestions,
      maxCount: 3,
    );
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

  /// Safely generate up to [maxCount] unique random questions.
  List<String> generateRandomQuestions({
    required List<String> allQuestions,
    int maxCount = 3,
  }) {
    if (allQuestions.isEmpty) return const [];

    final int count = maxCount.clamp(1, allQuestions.length);
    final random = Random();
    final selected = <String>{};

    while (selected.length < count) {
      selected.add(allQuestions[random.nextInt(allQuestions.length)]);
    }

    return selected.toList();
  }

  void onQuestionTap(String question) {
    // TODO: Replace this with real navigation / AI call
    debugPrint('Question tapped: $question');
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

          // Subjects title


          // "Ask AI" gradient card
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: InkWell(
                splashColor: Colors.white.withOpacity(0.1),
                highlightColor: Colors.white.withOpacity(0.1),
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AiChatApp.routeName,
                  );
                },
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/Ask_ai_img.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                  foregroundDecoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.17),
                ),


                ),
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
          const SizedBox(height: 12.0),

          // Subjects grid/rows (shows recently opened subjects)
          const SubjectsSection(),

          SizedBox(height: 12.0,),

          // Questions title
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Frequently asked questions:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  // Adjust color depending on your page background:
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // Expanded FAQ list
          Expanded(
            child: FrequentlyAskedQuestionsSection(
              questions: randomQuestions,
              onQuestionTap: onQuestionTap,
            ),
          ),
        ],
      ),
    );
  }
}