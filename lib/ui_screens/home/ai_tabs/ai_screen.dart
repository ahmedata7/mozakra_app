import 'dart:math';

import 'package:flutter/material.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});
static const String routename = "ai-screen" ;
  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final TextEditingController _searchController = TextEditingController();
  late List<String> subjects;
  final List<String> allSubjects = [
    'القرآن الكريم',
    'التفسير',
    'الحديث',
    'الفقه',
    'العقيدة',
    'السيرة النبوية',
    'التاريخ الإسلامي',
    'اللغة العربية',
    'الأخلاق والآداب',
    'الدعوة إلى الله',
  ];
  final List<Map<String, String>> faqs = [
    {'question': 'What is the first verse revealed in the Quran?', 'answer': 'The first verse revealed was: "Read in the name of your Lord who created" (Surah Al-Alaq, 96:1)'},
    {'question': 'Which surah is called the "Bride of the Quran"?', 'answer': 'Surah Ar-Rahman'},
    {'question': 'What is the longest surah in the Quran?', 'answer': 'Surah Al-Baqarah (The Cow)'},
  ];

  @override
  void initState() {
    super.initState();
    _shuffleSubjects();
  }

  void _shuffleSubjects() {
    final random = DateTime.now().millisecondsSinceEpoch;
    final shuffled = List<String>.from(allSubjects);
    shuffled.shuffle(Random(random));
    subjects = shuffled.take(4).toList(); // Show 4 random subjects
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFFFFDFC),
          ],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child:
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  mainAxisAlignment:MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.black,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20,),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'Ask me',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Search Bar
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      hintText: 'اكتب سؤالك هنا...',
                      hintStyle: const TextStyle(color: Colors.white70),
                      prefixIcon: const Icon(Icons.search, color: Colors.white70),
                      filled: true,
                      fillColor: Colors.black.withOpacity(0.6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,

                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Subjects Grid
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Subjects',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  flex: 2,
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      childAspectRatio: 2.0,
                    ),
                    itemCount: subjects.length,
                    itemBuilder: (context, index) {
                      final gradients = [
                        [0xFF548AD8, 0xFF8A4BD3],
                        [0xFFF33E62, 0xFFF79334],
                        [0xFF893E9C, 0xFFF82B73],
                        [0xFFD39646, 0xFFCCCCCD],
                      ];
                      final gradient = gradients[index % gradients.length];
                      return _buildSubjectCard(subjects[index], gradient[0], gradient[1]);
                    },
                  ),
                ),
                const SizedBox(height: 5),
                // Frequently Asked Questions
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Frequantly questions',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  flex: 3,
                  child: ListView.builder(
                    itemCount: faqs.length,
                    itemBuilder: (context, index) {
                      return _buildFAQItem(faqs[index]);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectCard(String subject,int color1,color2) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors:
            [Color(color1),
              Color(color2)],
          ),
        ),
        child: Center(
          child: Text(
            subject,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFAQItem(Map<String, String> faq) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.white.withOpacity(0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ExpansionTile(
        title: Text(
          faq['question']!,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.right,
        ),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            alignment: Alignment.centerRight,
            child: Text(
              faq['answer']!,
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.right,
            ),
          ),
        ],
        iconColor: Colors.white,
        collapsedIconColor: Colors.white,
      ),
    );
  }
}
