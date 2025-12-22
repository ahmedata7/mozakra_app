import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mozakra_app/services/user_service.dart';
import 'package:mozakra_app/services/auth_service.dart';
import 'package:mozakra_app/ui_screens/login_screen/login_screen.dart';

// Global state holder for user profile image
class UserProfileState {
  static final UserProfileState instance = UserProfileState.internal();

  factory UserProfileState() {
    return instance;
  }

  UserProfileState.internal();

  File? _profileImageFile;
  final List<VoidCallback> listeners = [];

  File? get profileImageFile => _profileImageFile;

  void setProfileImage(File? imageFile) {
    _profileImageFile = imageFile;
    notifyListeners();
  }

  void addListener(VoidCallback listener) {
    listeners.add(listener);
  }

  void removeListener(VoidCallback listener) {
    listeners.remove(listener);
  }

  void notifyListeners() {
    for (var listener in listeners) {
      listener();
    }
  }
}

class AccountScreen extends StatefulWidget {
  const AccountScreen({Key? key}) : super(key: key);

  @override
  State<AccountScreen> createState() => AccountScreenState();
}

class AccountScreenState extends State<AccountScreen> {
  late UserProfileState profileState;
  String? studentName;
  String? studentEmail;
  String? studentPhone;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    profileState = UserProfileState();
    profileState.addListener(onProfileImageChanged);
    _loadStudentData();
  }

  @override
  void dispose() {
    profileState.removeListener(onProfileImageChanged);
    super.dispose();
  }

  void onProfileImageChanged() {
    setState(() {});
  }

  Future<void> _loadStudentData() async {
    final name = await UserService.getStudentName();
    final email = await UserService.getStudentEmail();
    final phone = await UserService.getStudentPhone();
    if (mounted) {
      setState(() {
        studentName = name;
        studentEmail = email;
        studentPhone = phone;
        isLoading = false;
      });
    }
  }

  Future<void> _handleLogout() async {
    // Show confirmation dialog
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      // Clear all user data and tokens
      final authService = AuthService();
      await authService.clearToken();
      await UserService.clearStudentData();

      // Clear remember me preference
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('remember_me');

      // Clear profile image
      profileState.setProfileImage(null);

      // Navigate to login screen and clear navigation stack
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          LoginScreen.routeName,
              (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'STUDENT PROFILE',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),
            buildProfileHeader(),
            const SizedBox(height: 40),
            buildInfoItems(),
            const SizedBox(height: 40),
            buildLogoutButton(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget buildProfileHeader() {
    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: 3),
            borderRadius: BorderRadius.circular(60),
          ),
          child: profileState.profileImageFile != null
              ? ClipRRect(
            borderRadius: BorderRadius.circular(57),
            child: Image.file(
              profileState.profileImageFile!,
              fit: BoxFit.cover,
            ),
          )
              : const Center(
            child: Icon(Icons.person, size: 60, color: Colors.black),
          ),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: showEditPhotoDialog,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black, width: 1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'EDIT',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void showEditPhotoDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Change Profile Photo'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Choose an option to upload your profile photo'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                pickImageFromCamera();
              },
              child: const Text('Camera'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                pickImageFromGallery();
              },
              child: const Text('Gallery'),
            ),
          ],
        );
      },
    );
  }

  Future<void> pickImageFromCamera() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);

    if (image != null) {
      profileState.setProfileImage(File(image.path));
    }
  }

  Future<void> pickImageFromGallery() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      profileState.setProfileImage(File(image.path));
    }
  }

  Widget buildInfoItems() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          buildInfoItem(
            icon: Icons.person_outline,
            title: 'Name',
            subtitle: studentName ?? 'Not available',
          ),
          const SizedBox(height: 24),
          buildInfoItem(
            icon: Icons.info_outline,
            title: 'About',
            subtitle: 'Busy',
          ),
          const SizedBox(height: 24),
          buildInfoItem(
            icon: Icons.email_outlined,
            title: 'Email',
            subtitle: studentEmail ?? 'Not available',
          ),
          const SizedBox(height: 24),
          buildInfoItem(
            icon: Icons.phone_outlined,
            title: 'Phone',
            subtitle: studentPhone ?? 'Not available',
          ),
        ],
      ),
    );
  }

  Widget buildInfoItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 28, color: Colors.black),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildLogoutButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _handleLogout,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.logout, size: 20),
              SizedBox(width: 8),
              Text(
                'Logout',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
