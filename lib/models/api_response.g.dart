// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiResponse<T> _$ApiResponseFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => ApiResponse<T>(
  success: json['success'] as bool,
  message: json['message'] as String,
  data: _$nullableGenericFromJson(json['data'], fromJsonT),
  pagination: json['pagination'] == null
      ? null
      : PaginationMeta.fromJson(json['pagination'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ApiResponseToJson<T>(
  ApiResponse<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
  'data': _$nullableGenericToJson(instance.data, toJsonT),
  'pagination': instance.pagination,
};

T? _$nullableGenericFromJson<T>(
  Object? input,
  T Function(Object? json) fromJson,
) => input == null ? null : fromJson(input);

Object? _$nullableGenericToJson<T>(
  T? input,
  Object? Function(T value) toJson,
) => input == null ? null : toJson(input);

PaginationMeta _$PaginationMetaFromJson(Map<String, dynamic> json) =>
    PaginationMeta(
      page: (json['page'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      pages: (json['pages'] as num).toInt(),
    );

Map<String, dynamic> _$PaginationMetaToJson(PaginationMeta instance) =>
    <String, dynamic>{
      'page': instance.page,
      'limit': instance.limit,
      'total': instance.total,
      'pages': instance.pages,
    };

SalaryStatistics _$SalaryStatisticsFromJson(Map<String, dynamic> json) =>
    SalaryStatistics(
      averageSalary: _salaryFromJson(json['averageSalary']),
      minSalary: _salaryFromJson(json['minSalary']),
      maxSalary: _salaryFromJson(json['maxSalary']),
    );

Map<String, dynamic> _$SalaryStatisticsToJson(SalaryStatistics instance) =>
    <String, dynamic>{
      'averageSalary': _salaryToJson(instance.averageSalary),
      'minSalary': _salaryToJson(instance.minSalary),
      'maxSalary': _salaryToJson(instance.maxSalary),
    };

DepartmentDistribution _$DepartmentDistributionFromJson(
  Map<String, dynamic> json,
) => DepartmentDistribution(
  department: json['department'] as String,
  count: (json['count'] as num).toInt(),
);

Map<String, dynamic> _$DepartmentDistributionToJson(
  DepartmentDistribution instance,
) => <String, dynamic>{
  'department': instance.department,
  'count': instance.count,
};

EmployeeStats _$EmployeeStatsFromJson(Map<String, dynamic> json) =>
    EmployeeStats(
      totalEmployees: (json['totalEmployees'] as num).toInt(),
      activeEmployees: (json['activeEmployees'] as num?)?.toInt(),
      inactiveEmployees: (json['inactiveEmployees'] as num?)?.toInt(),
      departmentDistribution: (json['departmentDistribution'] as List<dynamic>)
          .map(
            (e) => DepartmentDistribution.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
      salaryStatistics: SalaryStatistics.fromJson(
        json['salaryStatistics'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$EmployeeStatsToJson(EmployeeStats instance) =>
    <String, dynamic>{
      'totalEmployees': instance.totalEmployees,
      'activeEmployees': instance.activeEmployees,
      'inactiveEmployees': instance.inactiveEmployees,
      'departmentDistribution': instance.departmentDistribution,
      'salaryStatistics': instance.salaryStatistics,
    };
