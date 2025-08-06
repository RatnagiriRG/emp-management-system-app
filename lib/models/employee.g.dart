// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Address _$AddressFromJson(Map<String, dynamic> json) => Address(
  street: json['street'] as String?,
  city: json['city'] as String?,
  state: json['state'] as String?,
  zipCode: json['zipCode'] as String?,
  country: json['country'] as String? ?? 'India',
);

Map<String, dynamic> _$AddressToJson(Address instance) => <String, dynamic>{
  'street': instance.street,
  'city': instance.city,
  'state': instance.state,
  'zipCode': instance.zipCode,
  'country': instance.country,
};

Employee _$EmployeeFromJson(Map<String, dynamic> json) => Employee(
  id: _idFromJson(json['id']),
  employeeId: _idFromJson(json['employeeId']),
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String,
  department: json['department'] as String,
  position: json['position'] as String,
  salary: _salaryFromJson(json['salary']),
  dateOfJoining: DateTime.parse(json['dateOfJoining'] as String),
  isActive: json['isActive'] as bool? ?? true,
  address: json['address'] == null
      ? null
      : Address.fromJson(json['address'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$EmployeeToJson(Employee instance) => <String, dynamic>{
  'id': _idToJson(instance.id),
  'employeeId': _idToJson(instance.employeeId),
  'firstName': instance.firstName,
  'lastName': instance.lastName,
  'email': instance.email,
  'phone': instance.phone,
  'department': instance.department,
  'position': instance.position,
  'salary': _salaryToJson(instance.salary),
  'dateOfJoining': instance.dateOfJoining.toIso8601String(),
  'isActive': instance.isActive,
  'address': instance.address,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};
