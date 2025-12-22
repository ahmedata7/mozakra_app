import 'package:flutter/material.dart';
import 'package:mozakra_app/services/auth_service.dart';
import 'package:mozakra_app/services/user_service.dart';
import 'package:mozakra_app/ui_screens/home/home_screen.dart';
import 'package:mozakra_app/ui_screens/login_screen/login_screen.dart';

class SplashScreen extends StatefulWidget {
  static const String routeName = "splash-screen";
  @override
  State<SplashScreen> createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  final _authService = AuthService();

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    // Wait for splash screen to show for at least 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    // Determine login state by presence of a stored token or user data
    final token = await _authService.getToken();
    if (!mounted) return;

    // If no token, direct to Login
    if (token == null || token.isEmpty) {
      Navigator.pushReplacementNamed(context, LoginScreen.routeName);
      return;
    }

    // Optional: ensure we have some user data cached; otherwise continue to Home
    final hasUserData = await UserService.hasStudentData();
    if (!mounted) return;

    if (hasUserData) {
      Navigator.pushReplacementNamed(context, HomeScreen.routeName);
    } else {
      // Token exists but no cached user data; still proceed to Home
      Navigator.pushReplacementNamed(context, HomeScreen.routeName);
    }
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
           ),
            ]
          ),
        )
      ],
    );
  }
}
