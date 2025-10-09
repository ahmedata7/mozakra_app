import 'package:flutter/material.dart';

class BottomItems extends StatelessWidget {
  String title;
  Function onClick;
  BottomItems({required this.title,required this.onClick});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(onPressed: onClick(),
        child: Text(title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w100
    ),
        )
    );
  }
}
