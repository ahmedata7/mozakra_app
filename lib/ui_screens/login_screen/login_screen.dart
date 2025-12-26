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
      Navigator.pushReplacementNamed(context, HomeScreen.routeName);
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> _onLogin() async {
    if (emailController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter your username');
      return;
    }

    if (passwordController.text.trim().isEmpty) {
      _showErrorSnackBar('Please enter your password');
      return;
    }

    setState(() {
      isLoggingIn = true;
      errorMessage = null;
    });

    try {
      final response = await _authService.login(
        userName: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (response.success) {
        await UserService.saveStudentDataFromApi(
          name: response.user.name,
          userName: response.user.userName,
          phone: response.user.phone,
        );

        final prefs = await SharedPreferences.getInstance();
        if (rememberMe) {
          await prefs.setBool('remember_me', true);
        } else {
          await prefs.remove('remember_me');
        }

        if (!mounted) return;
        Navigator.pushReplacementNamed(context, HomeScreen.routeName);
      } else {
        setState(() => isLoggingIn = false);
        _showErrorSnackBar(response.message);
      }
    } catch (e) {
      setState(() => isLoggingIn = false);
      _showErrorSnackBar(e.toString().replaceAll('Exception: ', ''));
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 20,),
            Padding(
              padding: const EdgeInsets.only(top: 70, bottom: 30),
              child: Image.asset(
                "assets/images/mozakra_img.png",
                height: 90,
              ),
            ),

            SizedBox(height: 40,),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: TextField(
                controller: emailController,
                decoration: _inputDecoration(
                  hint: 'Username',
                  icon: Icons.person_outline,
                ),
              ),
            ),

            SizedBox(height: 5,),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: TextField(
                controller: passwordController,
                obscureText: true,
                decoration: _inputDecoration(
                  hint: 'Password',
                  icon: Icons.password_outlined,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Checkbox(
                    value: rememberMe,
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() => rememberMe = v);
                    },
                  ),
                  const Text('Remember me'),
                ],
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: isLoggingIn ? null : _onLogin,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.withOpacity(0.5),
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 100,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: isLoggingIn
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Text(
                "Login",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  /// 🔹 InputDecoration with RECTANGLE borders (fixed)
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),

      enabledBorder:  OutlineInputBorder(
        borderRadius: BorderRadius.circular(20), // Rectangle
        borderSide: BorderSide(
          color: Colors.black54,
          width: 2,
        ),
      ),

      focusedBorder:  OutlineInputBorder(
        borderRadius: BorderRadius.circular(20), // Rectangle
        borderSide: BorderSide(
          color: Colors.blue,
          width: 2,
        ),
      ),
    );
  }
}
