import 'package:dio/dio.dart';

import '../models/employee.dart';
import '../models/api_response.dart';
import '../services/dio_service.dart';
import '../utils/constants.dart';

class EmployeeRepository {
  final Dio _dio = DioService().dio;

  // Get all employees with pagination
  Future<ApiResponse<List<Employee>>> getEmployees({
    int page = 1,
    int limit = 10,
    String? sortBy,
    String? sortOrder,
    String? department,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (sortBy != null) 'sortBy': sortBy,
        if (sortOrder != null) 'sortOrder': sortOrder,
        if (department != null) 'department': department,
      };

      final response = await _dio.get(
        ApiConstants.employees,
        queryParameters: queryParams,
      );

      return ApiResponse<List<Employee>>.fromJson(
        response.data,
        (json) => (json as List)
            .map((item) => Employee.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      if (e.response?.data != null) {
        return ApiResponse<List<Employee>>.fromJson(
          e.response!.data,
          (json) => <Employee>[],
        );
      }
      throw Exception(e.message ?? 'Failed to fetch employees');
    }
  }

  // Get employee by ID
  Future<Employee?> getEmployeeById(String id) async {
    try {
      final response = await _dio.get(
        ApiConstants.employeeById.replaceAll('{id}', id),
      );

      if (response.data['success'] == true) {
        return Employee.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get employee by employee ID
  Future<Employee?> getEmployeeByEmployeeId(String employeeId) async {
    try {
      final response = await _dio.get(
        ApiConstants.employeeByEmployeeId.replaceAll(
          '{employeeId}',
          employeeId,
        ),
      );

      if (response.data['success'] == true) {
        return Employee.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Create employee
  Future<ApiResponse<Employee>> createEmployee(
    Map<String, dynamic> employeeData,
  ) async {
    try {
      final response = await _dio.post(
        ApiConstants.employees,
        data: employeeData,
      );

      return ApiResponse<Employee>.fromJson(
        response.data,
        (json) => Employee.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      if (e.response?.data != null) {
        return ApiResponse<Employee>.fromJson(
          e.response!.data,
          (json) => Employee.fromJson({}),
        );
      }
      throw Exception(e.message ?? 'Failed to create employee');
    }
  }

  // Update employee
  Future<ApiResponse<Employee>> updateEmployee(
    String id,
    Map<String, dynamic> employeeData,
  ) async {
    try {
      final response = await _dio.put(
        ApiConstants.employeeById.replaceAll('{id}', id),
        data: employeeData,
      );

      return ApiResponse<Employee>.fromJson(
        response.data,
        (json) => Employee.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      // Handle specific backend errors  
      if (e.response?.statusCode == 400 && 
          e.response?.data['message']?.contains('updateById is not a function') == true) {
        // Backend method not implemented - this is a server-side issue
        return ApiResponse<Employee>(
          success: false,
          message: 'Edit operation not available: Server configuration error',
        );
      }
      
      if (e.response?.data != null) {
        return ApiResponse<Employee>.fromJson(
          e.response!.data,
          (json) => Employee.fromJson({}),
        );
      }
      throw Exception(e.message ?? 'Failed to update employee');
    }
  }

  // Delete employee (soft delete)
  Future<bool> deleteEmployee(String id) async {
    try {
      final response = await _dio.delete(
        ApiConstants.employeeById.replaceAll('{id}', id),
      );
      return response.data['success'] == true;
    } on DioException catch (e) {
      // Handle specific backend errors
      if (e.response?.statusCode == 404 && 
          e.response?.data['message']?.contains('deleteById is not a function') == true) {
        // Backend method not implemented - this is a server-side issue
        throw Exception('Delete operation not available: Server configuration error');
      }
      throw Exception(e.response?.data['message'] ?? 'Failed to delete employee');
    } catch (e) {
      throw Exception('Network error: Failed to delete employee');
    }
  }

  // Get employees by department
  Future<ApiResponse<List<Employee>>> getEmployeesByDepartment(
    String department,
  ) async {
    try {
      final response = await _dio.get(
        ApiConstants.employeesByDepartment.replaceAll(
          '{department}',
          department,
        ),
      );

      return ApiResponse<List<Employee>>.fromJson(
        response.data,
        (json) => (json as List)
            .map((item) => Employee.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      if (e.response?.data != null) {
        return ApiResponse<List<Employee>>.fromJson(
          e.response!.data,
          (json) => <Employee>[],
        );
      }
      throw Exception(e.message ?? 'Failed to fetch employees by department');
    }
  }

  // Search employees
  Future<ApiResponse<List<Employee>>> searchEmployees(String query) async {
    try {
      final response = await _dio.get(
        ApiConstants.searchEmployees,
        queryParameters: {'q': query},
      );

      return ApiResponse<List<Employee>>.fromJson(
        response.data,
        (json) => (json as List)
            .map((item) => Employee.fromJson(item as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      if (e.response?.data != null) {
        return ApiResponse<List<Employee>>.fromJson(
          e.response!.data,
          (json) => <Employee>[],
        );
      }
      throw Exception(e.message ?? 'Failed to search employees');
    }
  }

  // Get employee statistics
  Future<EmployeeStats?> getEmployeeStatistics() async {
    try {
      final response = await _dio.get(ApiConstants.employeeStatistics);

      if (response.data['success'] == true) {
        return EmployeeStats.fromJson(response.data['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
