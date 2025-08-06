import 'package:json_annotation/json_annotation.dart';

part 'user.g.dart';

@JsonSerializable()
class User {
  @JsonKey(name: 'id', fromJson: _idFromJson, toJson: _idToJson)
  final String? id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String role;
  final String? employeeId;
  final String? department;
  final bool isActive;
  final DateTime? lastLogin;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.employeeId,
    this.department,
    this.isActive = true,
    this.lastLogin,
    required this.createdAt,
    required this.updatedAt,
  });

  // Helper methods for JSON conversion of id field
  static String? _idFromJson(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static dynamic _idToJson(String? value) => value;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);

  String get fullName => '$firstName $lastName';

  bool get isAdmin => role == 'admin';
  bool get isHR => role == 'hr';
  bool get isManager => role == 'manager';
  bool get isEmployee => role == 'employee';

  bool get canManageEmployees => isAdmin || isHR;
  bool get canViewAllEmployees => isAdmin || isHR || isManager;
}
