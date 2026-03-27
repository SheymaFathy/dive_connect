enum UserStatus { pending, approved, rejected }

// ignore: camel_case_types
enum userRole { diver, tourist }

class UserModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final DateTime createdAt;
  final String image;
  final UserStatus? status;
  List<String>? tokens;

  UserModel({
    required this.id,
    required this.name,
    this.status,
    required this.email,
    this.phone,
    required this.image,
    required this.role,
    required this.createdAt,
    this.tokens,
  });

  factory UserModel.empty() {
    return UserModel(
      id: '',
      name: '',
      email: '',
      image: '',
      role: '',
      createdAt: DateTime.now(),
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString(),
      role: json['role']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
      tokens: json['tokens'] is List
          ? List<String>.from(json['tokens'])
          : json['tokens'] is String
              ? [json['tokens']]
              : null,
      status: json['status'] != null
          ? UserStatus.values.firstWhere(
              (element) => element.name == json['status']?.toString(),
              orElse: () => UserStatus.pending,
            )
          : UserStatus.pending,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'image': image,
      'created_at': createdAt.toIso8601String(),
      'tokens': tokens,
      'status': status?.name,
    };
  }
}
