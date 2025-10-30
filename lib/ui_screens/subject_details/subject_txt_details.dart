import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/subject_details/subject_screen.dart';
import 'package:mozakra_app/ui_screens/themes/theme_items.dart';

class SubjectTxtDetails extends StatelessWidget {
String title;
int index;
SubjectTxtDetails(this.index,this.title);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: (){
        Navigator.pushNamed(context,SubjectScreen.routeName,
        arguments: SubjectTxtDetails(index, title));
      },
      child: ClipRRect(borderRadius: BorderRadiusGeometry.circular(5),
      child: Container(
        alignment: Alignment.center,
        height: 60,
        width: double.infinity,
        color: Colors.white70,
        child: Text(title,style: TextStyle(fontSize: 25,color: Colors.black,fontWeight: FontWeight.w700),),
      ),),
    );
  }
}
class SubjectDetailsArgs{
  String subjectTitle;
  int subjectIndex;
  SubjectDetailsArgs(this.subjectIndex,this.subjectTitle);
}
