class UserModel {
  final String email;
  final String username;
  final String role;
  final String department;

  UserModel({
    required this.email,
    required this.username,
    required this.role,
    required this.department,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      email: json['email']?.toString() ?? '',
      username: json['username']?.toString() ?? json['NamaLengkap']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      department: json['department']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'email': email,
        'username': username,
        'role': role,
        'department': department,
      };

  bool get isAdmin => role.toUpperCase() == 'ADMIN';
}
