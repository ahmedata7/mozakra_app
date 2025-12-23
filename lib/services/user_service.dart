import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class UserService {
  static const String _studentNameKey = 'student_name';
  static const String _studentEmailKey = 'student_email';
  static const String _studentPhoneKey = 'student_phone';

  /// Save student data (called after successful API login)
  /// Note: The API returns userName, we'll use it as email for display purposes
  static Future<void> saveStudentData({
    required String name,
    required String email,
    String? phone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_studentNameKey, name);
    await prefs.setString(_studentEmailKey, email);
    if (phone != null) {
      await prefs.setString(_studentPhoneKey, phone);
    }
  }

  /// Save student data from API response (UserModel)
  static Future<void> saveStudentDataFromApi({
    required String name,
    required String userName,
    String? phone,
  }) async {
    await saveStudentData(
      name: name,
      email: userName, // Using userName as email since API doesn't provide email
      phone: phone,
    );
  }

  /// Get student name from storage
  static Future<String?> getStudentName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_studentNameKey);
  }

  /// Get student email from storage
  static Future<String?> getStudentEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_studentEmailKey);
  }

  /// Get student phone number from storage
  static Future<String?> getStudentPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_studentPhoneKey);
  }

  /// Clear all student data (for logout)
  static Future<void> clearStudentData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_studentNameKey);
    await prefs.remove(_studentEmailKey);
    await prefs.remove(_studentPhoneKey);
  }

  /// Check if student data exists
  static Future<bool> hasStudentData() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_studentNameKey) ||
        prefs.containsKey(_studentEmailKey) ||
        prefs.containsKey(_studentPhoneKey);
  }

  /// Get current user as UserModel (for sharing functionality)
  static Future<UserModel?> getCurrentUser() async {
    try {
      final name = await getStudentName();
      final email = await getStudentEmail();
      final phone = await getStudentPhone();
      
      if (name == null || email == null) {
        return null;
      }
      
      // Create a mock UserModel for current user
      // In production, this would come from actual authentication
      return UserModel(
        id: 'current_user', // Mock ID for demo
        userName: email,
        name: name,
        roles: ['user'],
        phone: phone,
      );
    } catch (e) {
      return null;
    }
  }
}
