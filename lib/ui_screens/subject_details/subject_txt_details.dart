import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/themes/theme_items.dart';

class SubjectTxtDetails extends StatelessWidget {
  final String title;
  final int index;
  
  const SubjectTxtDetails(this.index, this.title);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // Navigation handled by parent widget
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Container(
          alignment: Alignment.center,
          height: 60,
          width: double.infinity,
          color: Colors.white70,
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 25,
              color: Colors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class SubjectDetailsArgs {
  final String subjectTitle;
  final int subjectIndex;
  
  SubjectDetailsArgs(this.subjectIndex, this.subjectTitle);
}
