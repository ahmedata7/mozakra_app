import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/home/bottom_items.dart';

class HomeScreen extends StatelessWidget {
static const String routeName = "home-screen";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
        Row(
          children: [
            Text('Mozakra App',style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w500,
              color: Colors.white
            ),),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 50)),
            IconButton(
                onPressed: (){},
                icon: Icon(
                  Icons.notifications,
                  size: 35,
                )
            ),
            IconButton(
                onPressed: (){},
                icon: ImageIcon(
                  AssetImage('assets/images/user-image.png'),
                  size: 50,
                )
            )

          ],
        ),
        backgroundColor: Colors.transparent,
      ),
      backgroundColor: Color(0xFF6690E0),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Row(
              children: [
                Text('Hi Ahmed,',style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                ),),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Text('Subjects,',style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: (){},
                  child: Image.asset("assets/images/Ask_ai_img.png",)),
            ],
          ),
          Expanded(
            child: Row(
              children: [
                BottomItems(title: "maths", onClick: (){}),
                BottomItems(title: "Chemstry", onClick: (){}),
              ],
            ),
          ),
          Expanded(
            child: Row(children: [
              BottomItems(title: "Electronics", onClick: (){}),
              BottomItems(title: "English", onClick: (){}),
            ],),
          ),
        ],
      ),
    );
  }
}
