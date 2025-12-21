import 'dart:math';
import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/home/subjects_tabs/subjects_screen.dart';
import 'package:mozakra_app/ui_screens/home/bottom_items.dart';

class HomeScreenItms extends StatefulWidget {
  const HomeScreenItms({super.key});

  @override
  State<HomeScreenItms> createState() => _HomeScreenItmsState();
}

class _HomeScreenItmsState extends State<HomeScreenItms> {
  // List of sample questions
  final List<String> _allQuestions = [
    'What is the capital of France?',
    'Solve: 2x + 5 = 15',
    'What is the chemical formula for water?',
    'Who wrote "Romeo and Juliet"?',
    'What is the square root of 64?',
    'What is the largest planet in our solar system?',
    'What is the formula for the area of a circle?',
    'Who discovered gravity?',
    'What is the speed of light?',
    'What is the capital of Japan?'
  ];

  // List to hold the selected random questions
  late final List<String> _randomQuestions;

  @override
  void initState() {
    super.initState();
    _selectRandomQuestions();
  }

  void _selectRandomQuestions() {
    final random = Random();
    final selected = <String>{};
    
    // Make sure we don't have duplicate questions
    while (selected.length < 3) {
      selected.add(_allQuestions[random.nextInt(_allQuestions.length)]);
    }
    
    setState(() {
      _randomQuestions = selected.toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
      // Welcome section
      Padding(
        padding: const EdgeInsets.all(15.0),
        child: Row(
          children: [
            Text(
              'Hi Ahmed,',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),

      // Subjects section
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Text(
              'Subjects,',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Container(
            height: 100,
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFF12B7E0),
                    Color(0xFF22DFC0)],
                )
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      // Navigate to subjects screen to select a subject
                      // Then user can navigate to transition screen from there
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SubjectsScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Color(0xFF00BFA5), // Teal color from the design
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      elevation: 3,
                      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'ASK AI',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF00BFA5),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward,
                          color: Color(0xFF00BFA5),
                          size: 28,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      SizedBox(height: 15.0),
      Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(
                right: 10.0,
                left: 18,
                bottom: 10,
              ),
              child: BottomItems(title: "Maths", on_click: () {}),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 18, left: 5, bottom: 10),
              child: BottomItems(title: "Chemistry", on_click: () {}),
            ),
          ),
        ],
      ),
      Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 10.0, left: 18, top: 5),
              child: BottomItems(title: "Database", on_click: () {}),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 18, left: 5, top: 5),
              child: BottomItems(title: "English", on_click: () {}),
            ),
          ),
        ],
      ),

      // Questions section
      Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            Text(
              "Frequently asked questions:",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),

      // Random question buttons
      Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8.0),
          child: ListView.builder(
            itemCount: _randomQuestions.length,
            itemBuilder: (context, index) {
              final question = _randomQuestions[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: 40, // Ensure minimum height for tap target
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      // Handle question tap
                      print('Question tapped: $question');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.1),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.white24, width: 1),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Text(
                              question,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.white70),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      ],
    );
  }
}
