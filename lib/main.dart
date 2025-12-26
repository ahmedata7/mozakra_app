import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/home/ai_tabs/ai_screen.dart';
import 'package:mozakra_app/ui_screens/home/home_screen.dart';
import 'package:mozakra_app/ui_screens/home/subjects_tabs/subjects_screen.dart';
import 'package:mozakra_app/ui_screens/login_screen/login_screen.dart';
import 'package:mozakra_app/ui_screens/splash_screen.dart';
void main() {
  runApp( MyApp());
}

class MyApp extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName : (context) => SplashScreen(),
        LoginScreen.routeName : (context) => LoginScreen(),
        HomeScreen.routeName : (context) => HomeScreen(),
        SubjectsScreen.routeName : (context) => SubjectsScreen(),
        AiChatApp.routeName : (context) => AiChatScreen(),
      },
    );
  }
}
