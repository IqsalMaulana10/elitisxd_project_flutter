/// Model representing User Entity (both User and Admin).
class UserModel {
  final int id;
  final String? name;
  final String username;
  final String email;
  final String role; // 'user' or 'admin'
  final String? avatar;

  UserModel({
    required this.id,
    this.name,
    required this.username,
    required this.email,
    required this.role,
    this.avatar,
  });

  // Boilerplate JSON converters
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString(),
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'user',
      avatar: json['avatar']?.toString(),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'role': role,
      'avatar': avatar,
    };
  }
}
