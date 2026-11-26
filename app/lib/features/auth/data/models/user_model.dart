/// Model User sesuai blueprint response:
/// { id, name, email, role, is_active }
class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? photoUrl;
  final bool isActive;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.photoUrl,
    required this.isActive,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      photoUrl: json['photo_url'] as String?,
      isActive: json['is_active'] as bool,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'photo_url': photoUrl,
        'is_active': isActive,
      };

  bool get isAdmin => role == 'admin';

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    String? photoUrl,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
    );
  }
}
