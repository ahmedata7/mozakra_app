import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/home/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mozakra_app/services/user_service.dart';
import 'package:mozakra_app/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  static const String routeName = "login-screen";

  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool rememberMe = false;
  bool isLoading = true;
  bool isLoggingIn = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    checkExistingLogin();
  }

  Future<void> checkExistingLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final alreadyLoggedIn = prefs.getBool('remember_me') ?? false;
    if (!mounted) return;
    if (alreadyLoggedIn) {
      // User chose "remember me" previously; skip login
      Navigator.pushReplacementNamed(context, HomeScreen.routeName);
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> _onLogin() async {
    // Validate inputs
    if (emailController.text.trim().isEmpty) {
      setState(() {
        errorMessage = 'Please enter your username';
      });
      _showErrorSnackBar('Please enter your username');
      return;
    }

    if (passwordController.text.trim().isEmpty) {
      setState(() {
        errorMessage = 'Please enter your password';
      });
      _showErrorSnackBar('Please enter your password');
      return;
    }

    setState(() {
      isLoggingIn = true;
      errorMessage = null;
    });

    try {
      // Call login API
      final response = await _authService.login(
        userName: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (response.success) {
        // Save user data to local storage
        await UserService.saveStudentDataFromApi(
          name: response.user.name,
          userName: response.user.userName,
          phone: response.user.phone,
        );

        // Save remember me preference
        final prefs = await SharedPreferences.getInstance();
        if (rememberMe) {
          await prefs.setBool('remember_me', true);
        } else {
          await prefs.remove('remember_me');
        }

        if (!mounted) return;

        // Navigate to home screen
        Navigator.pushReplacementNamed(context, HomeScreen.routeName);
      } else {
        setState(() {
          errorMessage = response.message;
          isLoggingIn = false;
        });
        _showErrorSnackBar(response.message);
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString().replaceAll('Exception: ', '');
        isLoggingIn = false;
      });
      _showErrorSnackBar(e.toString().replaceAll('Exception: ', ''));
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 70.0, bottom: 30),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Image.asset("assets/images/mozakra_img.png")],
              ),
            ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    top: 8.0,
                    left: 20.0,
                    bottom: 4.0,
                    right: 20.0,
                  ),
                  child: TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.black54, width: 2.0),
                      ),
                      hintText: 'Username',
                      hintStyle: TextStyle(color: Colors.black45),
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    top: 8.0,
                    left: 20.0,
                    bottom: 2.0,
                    right: 20.0,
                  ),
                  child: TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.black54, width: 2.0),
                      ),
                      hintText: 'Password',
                      prefixIcon: Icon(Icons.password_outlined),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    children: [
                      Checkbox(
                        value: rememberMe,
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => rememberMe = value);
                        },
                      ),
                      const Text(
                        'Remember me',
                        style: TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: isLoggingIn ? null : _onLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:  Colors.blue.withOpacity(0.5),
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 100,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    disabledBackgroundColor: const Color(0xFF0288D1).withOpacity(0.6),
                  ),
                  child: isLoggingIn
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : const Text(
                    "login",
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 20), // Add bottom padding
              ],
            ),
          ],
        ),
      ),
    );
  }
}