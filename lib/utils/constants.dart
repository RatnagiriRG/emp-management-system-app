class ApiConstants {
  // Base URL - update this to match your backend URL
  // static const String baseUrl = 'http://localhost:5000/api';
  static const String baseUrl =
      'https://emp-management-system-nodejs.onrender.com/api';
  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh-token';
  static const String changePassword = '/auth/change-password';
  static const String profile = '/auth/profile';
  static const String verify = '/auth/verify';

  // Employee endpoints
  static const String employees = '/employees';
  static const String employeeById = '/employees/{id}';
  static const String employeeByEmployeeId =
      '/employees/employee-id/{employeeId}';
  static const String employeesByDepartment =
      '/employees/department/{department}';
  static const String searchEmployees = '/employees/search';
  static const String employeeStatistics = '/employees/statistics';

  // System endpoints
  static const String health = '/health';

  // Storage keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';

  // Request timeouts
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 30000; // 30 seconds
  static const int sendTimeout = 30000; // 30 seconds
}
