import 'package:flutter/material.dart';
import 'package:mozakra_app/services/auth_service.dart';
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
    
    if (mounted) {
      final rememberMe = await _authService.getRememberMe();
      
      // If remember me is false, clear saved credentials
      if (!rememberMe) {
        await _authService.logout();
      }
      
      final isLoggedIn = await _authService.isLoggedIn();
      
      // Navigate based on login status and remember me preference
      if (isLoggedIn && rememberMe) {
        Navigator.pushReplacementNamed(context, HomeScreen.routeName);
      } else {
        Navigator.pushReplacementNamed(context, LoginScreen.routeName);
      }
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
              color: Colors.white,
           ),
            ]
          ),
        )
      ],
    );
  }
}
