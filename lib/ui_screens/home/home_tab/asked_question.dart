import 'package:flutter/material.dart';

class FrequentlyAskedQuestionsSection extends StatelessWidget {
  final List<String> questions;
  final void Function(String) onQuestionTap;

  const FrequentlyAskedQuestionsSection({
    super.key,
    required this.questions,
    required this.onQuestionTap,
  });

  @override
  Widget build(BuildContext context) {
    if (questions.isEmpty) {
      return const Center(
        child: Text(
          'No questions available yet.',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
      itemBuilder: (context, index) {
        final q = questions[index];
        return Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 2,
          child: ListTile(
            leading: const Icon(Icons.help_outline, color: Color(0xFF00BFA5)),
            title: Text(
              q,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onQuestionTap(q),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemCount: questions.length,
    );
  }
}
