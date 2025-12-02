import 'package:flutter/material.dart';
import 'package:mozakra_app/ui_screens/account_screen/account_screen.dart';

class AccountIconWidget extends StatefulWidget {
  final double size;
  final UserProfileState? profileState;

  const AccountIconWidget({
    Key? key,
    this.size = 36,
    this.profileState,
  }) : super(key: key);

  @override
  State<AccountIconWidget> createState() => _AccountIconWidgetState();
}

class _AccountIconWidgetState extends State<AccountIconWidget> {
  late UserProfileState _profileState;

  @override
  void initState() {
    super.initState();
    _profileState = widget.profileState ?? UserProfileState();
    _profileState.addListener(_onProfileImageChanged);
  }

  @override
  void dispose() {
    _profileState.removeListener(_onProfileImageChanged);
    super.dispose();
  }

  void _onProfileImageChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AccountScreen()),
        );
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: _profileState.profileImageFile != null
            ? Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: FileImage(_profileState.profileImageFile!),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            : const CircleAvatar(
                backgroundColor: Colors.grey,
                child: Icon(Icons.person, color: Colors.white, size: 20),
              ),
      ),
    );
  }
}
