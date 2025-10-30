import 'package:flutter/material.dart';
typedef onClick = Function();
class BottomItems extends StatelessWidget {
  String title;
  onClick on_click;
  BottomItems({required this.title,required this.on_click});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(onPressed: on_click(),
        child: Text(title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black
    ),
        ),
        style:
        ElevatedButton.styleFrom(
          disabledBackgroundColor: Colors.white70,
            padding: EdgeInsetsGeometry.symmetric(vertical: 17,horizontal: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(10))),
    );
  }
}
