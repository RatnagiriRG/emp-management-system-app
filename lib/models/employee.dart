import 'package:json_annotation/json_annotation.dart';

part 'employee.g.dart';

// Custom converter for ID fields that might come as int or string
String? _idFromJson(dynamic id) {
  if (id == null) return null;
  return id.toString();
}

dynamic _idToJson(String? id) {
  if (id == null) return null;
  return id;
}

// Custom converter for salary field that might come as string or number
double _salaryFromJson(dynamic salary) {
  if (salary == null) return 0.0;
  if (salary is double) return salary;
  if (salary is int) return salary.toDouble();
  if (salary is String) {
    return double.tryParse(salary) ?? 0.0;
  }
  return 0.0;
}

dynamic _salaryToJson(double salary) {
  return salary;
}

@JsonSerializable()
class Address {
  final String? street;
  final String? city;
  final String? state;
  final String? zipCode;
  final String? country;

  Address({
    this.street,
    this.city,
    this.state,
    this.zipCode,
    this.country = 'India',
  });

  factory Address.fromJson(Map<String, dynamic> json) =>
      _$AddressFromJson(json);
  Map<String, dynamic> toJson() => _$AddressToJson(this);

  String get formattedAddress {
    final parts = [
      street,
      city,
      state,
      zipCode,
      country,
    ].where((part) => part != null && part.isNotEmpty).toList();
    return parts.join(', ');
  }
}

@JsonSerializable()
class Employee {
  @JsonKey(name: 'id', fromJson: _idFromJson, toJson: _idToJson)
  final String? id;
  @JsonKey(name: 'employeeId', fromJson: _idFromJson, toJson: _idToJson)
  final String? employeeId;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String department;
  final String position;
  @JsonKey(fromJson: _salaryFromJson, toJson: _salaryToJson)
  final double salary;
  final DateTime dateOfJoining;
  final bool isActive;
  final Address? address;
  final DateTime createdAt;
  final DateTime updatedAt;

  Employee({
    this.id,
    this.employeeId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.department,
    required this.position,
    required this.salary,
    required this.dateOfJoining,
    this.isActive = true,
    this.address,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Employee.fromJson(Map<String, dynamic> json) =>
      _$EmployeeFromJson(json);
  Map<String, dynamic> toJson() => _$EmployeeToJson(this);

  String get fullName => '$firstName $lastName';

  String get formattedSalary => '₹${salary.toStringAsFixed(2)}';
}

// Enum for departments
enum Department {
  @JsonValue('HR')
  hr('HR'),
  @JsonValue('IT')
  it('IT'),
  @JsonValue('Finance')
  finance('Finance'),
  @JsonValue('Marketing')
  marketing('Marketing'),
  @JsonValue('Operations')
  operations('Operations'),
  @JsonValue('Sales')
  sales('Sales');

  const Department(this.value);
  final String value;

  static Department fromString(String value) {
    return Department.values.firstWhere(
      (dept) => dept.value == value,
      orElse: () => Department.it,
    );
  }
}
