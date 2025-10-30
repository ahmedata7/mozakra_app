import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/home/bottom_items.dart';

class HomeScreenItms extends StatelessWidget {
  const HomeScreenItms({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(15.0),
          child: Row(
            children: [
              Text(
                'Hi Ahmed,',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Text(
                'Subjects,',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            alignment: Alignment.center,
            children: [
              InkWell(onTap: (){},
                  child: Image.asset("assets/images/Ask_ai_img.png",)),
            ],
          ),
        ),

        SizedBox(height: 35.0),
        Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(
                  right: 10.0,
                  left: 18,
                  bottom: 10,
                ),
                child: BottomItems(title: "maths", on_click: () {}),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 18, left: 5, bottom: 10),
                child: BottomItems(title: "Chemstry", on_click: () {}),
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
        SizedBox(height: 7.0),
        Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(
                right: 18,
                left: 5,
                top: 5,
                bottom: 10,
              ),
              child: Text(
                "Frequently asked questions:",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w300,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        Expanded(
          child: ListView.builder(itemBuilder: (context,index){
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          right: 18.0,
                          left: 18,
                          bottom: 10,
                        ),
                        child: BottomItems(
                          title: "The average of first 50 natural numbers?",
                          on_click: () {},
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },itemCount: 5,),
        )
      ],
    );
  }
}
