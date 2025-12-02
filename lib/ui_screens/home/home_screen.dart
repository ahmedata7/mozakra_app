import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/home/ai_tabs/ai_screen.dart';
import 'package:mozakra_app/ui_screens/home/buttom_nav_items.dart';
import 'package:mozakra_app/ui_screens/home/home_tab/home_screen_itms.dart';
import 'package:mozakra_app/ui_screens/home/subjects_tabs/subjects_screen.dart';
import 'package:mozakra_app/ui_screens/account_icon_botton/account_icon_widget.dart';

class HomeScreen extends StatefulWidget {
static const String routeName = "home-screen";

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  var tabs = [HomeScreenItms(),SubjectsScreen()];
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.center,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF6690E0),
          Color(0xFF000000)])
      ),
      child: Scaffold(
        appBar: AppBar(
          title:
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Mozakra App',style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                color: Colors.white
              ),),
              AccountIconWidget(size:40)

            ],
          ),
          backgroundColor: Colors.transparent,
        ),
        backgroundColor: Colors.transparent,
        body: tabs[selectedIndex],

        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(8.0),
          child: ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(30),
            child: BottomNavigationBar(
                onTap:(index){
                  setState(() {
                    selectedIndex = index ;
                  });
                } ,
                currentIndex: selectedIndex,
                items: [
                  BottomNavItem('Home', 'assets/images/home_ic.png'),
                  BottomNavItem('Subjects', 'assets/images/subjects_ic.png'),
                ]),
          ),
        )
      ),
    );
  }
}
