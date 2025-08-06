import 'package:flutter/material.dart';

import '../models/employee.dart';
import '../models/api_response.dart';
import '../repositories/employee_repository.dart';

class EmployeeViewModel extends ChangeNotifier {
  final EmployeeRepository _employeeRepository = EmployeeRepository();

  List<Employee> _employees = [];
  Employee? _selectedEmployee;
  EmployeeStats? _statistics;
  bool _isLoading = false;
  String? _errorMessage;
  PaginationMeta? _paginationMeta;

  // Getters
  List<Employee> get employees => _employees;
  Employee? get selectedEmployee => _selectedEmployee;
  EmployeeStats? get statistics => _statistics;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  PaginationMeta? get paginationMeta => _paginationMeta;

  // Get all employees
  Future<void> getEmployees({
    int page = 1,
    int limit = 10,
    String? sortBy,
    String? sortOrder,
    String? department,
    bool clearPrevious = true,
  }) async {
    if (clearPrevious || page == 1) {
      _setLoading(true);
    }
    _clearError();

    try {
      final response = await _employeeRepository.getEmployees(
        page: page,
        limit: limit,
        sortBy: sortBy,
        sortOrder: sortOrder,
        department: department,
      );

      if (response.success && response.data != null) {
        if (clearPrevious || page == 1) {
          _employees = response.data!;
        } else {
          // Append for pagination
          _employees.addAll(response.data!);
        }
        _paginationMeta = response.pagination;
      } else {
        _setError(response.message);
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Get employee by ID
  Future<void> getEmployeeById(String id) async {
    _setLoading(true);
    _clearError();

    try {
      final employee = await _employeeRepository.getEmployeeById(id);
      if (employee != null) {
        _selectedEmployee = employee;
      } else {
        _setError('Employee not found');
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Get employee by employee ID
  Future<void> getEmployeeByEmployeeId(String employeeId) async {
    _setLoading(true);
    _clearError();

    try {
      final employee = await _employeeRepository.getEmployeeByEmployeeId(
        employeeId,
      );
      if (employee != null) {
        _selectedEmployee = employee;
      } else {
        _setError('Employee not found');
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Create employee
  Future<bool> createEmployee(Map<String, dynamic> employeeData) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _employeeRepository.createEmployee(employeeData);

      if (response.success && response.data != null) {
        _employees.insert(0, response.data!);
        // Refresh statistics after creation
        await getEmployeeStatistics();
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  // Update employee
  Future<bool> updateEmployee(
    String id,
    Map<String, dynamic> employeeData,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _employeeRepository.updateEmployee(
        id,
        employeeData,
      );

      if (response.success && response.data != null) {
        final index = _employees.indexWhere((emp) => emp.id == id);
        if (index != -1) {
          _employees[index] = response.data!;
        }
        if (_selectedEmployee?.id == id) {
          _selectedEmployee = response.data!;
        }
        // Refresh statistics after update
        await getEmployeeStatistics();
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError(response.message);
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  // Delete employee
  Future<bool> deleteEmployee(String id) async {
    _setLoading(true);
    _clearError();

    try {
      final success = await _employeeRepository.deleteEmployee(id);

      if (success) {
        _employees.removeWhere((emp) => emp.id == id);
        if (_selectedEmployee?.id == id) {
          _selectedEmployee = null;
        }
        // Refresh statistics after deletion
        await getEmployeeStatistics();
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _setError('Failed to delete employee');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  // Get employees by department
  Future<void> getEmployeesByDepartment(String department) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _employeeRepository.getEmployeesByDepartment(
        department,
      );

      if (response.success && response.data != null) {
        _employees = response.data!;
      } else {
        _setError(response.message);
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Search employees
  Future<void> searchEmployees(String query) async {
    _setLoading(true);
    _clearError();

    try {
      final response = await _employeeRepository.searchEmployees(query);

      if (response.success && response.data != null) {
        _employees = response.data!;
      } else {
        _setError(response.message);
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Get employee statistics
  Future<void> getEmployeeStatistics() async {
    _setLoading(true);
    _clearError();

    try {
      final stats = await _employeeRepository.getEmployeeStatistics();
      if (stats != null) {
        // Store the statistics as received from API
        // Active/inactive counts will be calculated in the UI from loaded employee data
        _statistics = stats;
      } else {
        _setError('Failed to load statistics');
      }
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Load more employees (for pagination)
  Future<void> loadMoreEmployees({
    String? sortBy,
    String? sortOrder,
    String? department,
  }) async {
    if (_paginationMeta != null &&
        _paginationMeta!.page < _paginationMeta!.pages &&
        !_isLoading) {
      await getEmployees(
        page: _paginationMeta!.page + 1,
        limit: _paginationMeta!.limit,
        sortBy: sortBy,
        sortOrder: sortOrder,
        department: department,
        clearPrevious: false,
      );
    }
  }

  // Set selected employee
  void setSelectedEmployee(Employee? employee) {
    _selectedEmployee = employee;
    notifyListeners();
  }

  // Clear employees list
  void clearEmployees() {
    _employees.clear();
    _paginationMeta = null;
    notifyListeners();
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }
}
