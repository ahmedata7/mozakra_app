class UserModel {
  final String id;
  final String userName;
  final String name;
  final List<String> roles;
  final String phone;

  UserModel({
    required this.id,
    required this.userName,
    required this.name,
    required this.roles,
    required this.phone,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] as String,
      userName: json['userName'] as String,
      name: json['name'] as String,
      roles: List<String>.from(json['roles'] as List),
      phone: json['phone'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userName': userName,
      'name': name,
      'roles': roles,
      'phone': phone,
    };
  }
}
