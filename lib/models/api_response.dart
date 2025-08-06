import 'package:json_annotation/json_annotation.dart';

part 'api_response.g.dart';

// Custom converter for salary values that might come as string or number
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

@JsonSerializable(genericArgumentFactories: true)
class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;
  final PaginationMeta? pagination;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
    this.pagination,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$ApiResponseFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$ApiResponseToJson(this, toJsonT);
}

@JsonSerializable()
class PaginationMeta {
  final int page;
  final int limit;
  final int total;
  final int pages;

  PaginationMeta({
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) =>
      _$PaginationMetaFromJson(json);
  Map<String, dynamic> toJson() => _$PaginationMetaToJson(this);
}

@JsonSerializable()
class SalaryStatistics {
  @JsonKey(fromJson: _salaryFromJson, toJson: _salaryToJson)
  final double averageSalary;
  @JsonKey(fromJson: _salaryFromJson, toJson: _salaryToJson)
  final double minSalary;
  @JsonKey(fromJson: _salaryFromJson, toJson: _salaryToJson)
  final double maxSalary;

  SalaryStatistics({
    required this.averageSalary,
    required this.minSalary,
    required this.maxSalary,
  });

  factory SalaryStatistics.fromJson(Map<String, dynamic> json) =>
      _$SalaryStatisticsFromJson(json);
  Map<String, dynamic> toJson() => _$SalaryStatisticsToJson(this);
}

@JsonSerializable()
class DepartmentDistribution {
  final String department;
  final int count;

  DepartmentDistribution({required this.department, required this.count});

  factory DepartmentDistribution.fromJson(Map<String, dynamic> json) =>
      _$DepartmentDistributionFromJson(json);
  Map<String, dynamic> toJson() => _$DepartmentDistributionToJson(this);
}

@JsonSerializable()
class EmployeeStats {
  final int totalEmployees;
  final int? activeEmployees; // Made optional since backend doesn't provide it
  final int?
  inactiveEmployees; // Made optional since backend doesn't provide it
  final List<DepartmentDistribution> departmentDistribution;
  final SalaryStatistics salaryStatistics;

  EmployeeStats({
    required this.totalEmployees,
    this.activeEmployees,
    this.inactiveEmployees,
    required this.departmentDistribution,
    required this.salaryStatistics,
  });

  factory EmployeeStats.fromJson(Map<String, dynamic> json) =>
      _$EmployeeStatsFromJson(json);
  Map<String, dynamic> toJson() => _$EmployeeStatsToJson(this);
}
