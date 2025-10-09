import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/login_screen/login_screen.dart';

class SplashScreen extends StatefulWidget {
  static const String routeName = "splash-screen";
  @override
  State<SplashScreen> createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  void initState(){
    super.initState();
    Future.delayed(Duration(seconds: 4),(){
      Navigator.pushReplacementNamed(context,LoginScreen.routeName);
    });
  }
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [Image.asset("assets/images/splash_screen.png",
              fit: BoxFit.fill,
              height: double.infinity,
              width: double.infinity,
              color: Colors.white,
           ),
            ]
          ),
        )
      ],
    );
  }
}
