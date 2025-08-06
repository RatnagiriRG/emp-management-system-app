import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../view_models/auth_view_model.dart';
import '../../view_models/employee_view_model.dart';
import '../../models/employee.dart';
import 'employee_form_screen.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedDepartment;
  String? _statusFilter; // 'active', 'inactive', or null for all
  String _sortBy = 'firstName';
  String _sortOrder = 'asc';

  @override
  void initState() {
    super.initState();
    // Employee data loading is now handled at MainNavigation level
    // This screen will display already loaded data
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _searchEmployees(String query) {
    final employeeViewModel = context.read<EmployeeViewModel>();
    if (query.isEmpty) {
      employeeViewModel.getEmployees(
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        department: _selectedDepartment,
      );
    } else {
      employeeViewModel.searchEmployees(query);
    }
  }

  void _filterByDepartment(String? department) {
    setState(() {
      _selectedDepartment = department;
      _searchController.clear();
    });
    final employeeViewModel = context.read<EmployeeViewModel>();
    employeeViewModel.getEmployees(
      sortBy: _sortBy,
      sortOrder: _sortOrder,
      department: department,
    );
  }

  void _filterByStatus(String? status) {
    setState(() {
      _statusFilter = status;
    });
    // Status filtering will be handled in the build method by filtering the displayed list
  }

  void _changeSorting(String sortBy, String sortOrder) {
    setState(() {
      _sortBy = sortBy;
      _sortOrder = sortOrder;
    });
    final employeeViewModel = context.read<EmployeeViewModel>();
    employeeViewModel.getEmployees(
      sortBy: sortBy,
      sortOrder: sortOrder,
      department: _selectedDepartment,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employees'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          // Search and filter bar
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Column(
              children: [
                // Search bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search employees...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _searchEmployees('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: _searchEmployees,
                ),
                const SizedBox(height: 16),

                // Filter and sort row
                Row(
                  children: [
                    // Department filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedDepartment,
                        decoration: InputDecoration(
                          labelText: 'Department',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text('All Departments'),
                          ),
                          ...Department.values.map((dept) {
                            return DropdownMenuItem<String>(
                              value: dept.value,
                              child: Text(dept.value),
                            );
                          }),
                        ],
                        onChanged: _filterByDepartment,
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Status filter
                    Expanded(
                      child: Consumer<EmployeeViewModel>(
                        builder: (context, employeeViewModel, child) {
                          final totalCount = employeeViewModel.employees.length;
                          final activeCount = employeeViewModel.employees
                              .where((e) => e.isActive)
                              .length;
                          final inactiveCount = employeeViewModel.employees
                              .where((e) => !e.isActive)
                              .length;

                          return DropdownButtonFormField<String>(
                            value: _statusFilter,
                            decoration: InputDecoration(
                              labelText: 'Status',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            items: [
                              DropdownMenuItem<String>(
                                value: null,
                                child: Text('All ($totalCount)'),
                              ),
                              DropdownMenuItem<String>(
                                value: 'active',
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.green,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text('Active ($activeCount)'),
                                  ],
                                ),
                              ),
                              DropdownMenuItem<String>(
                                value: 'inactive',
                                child: Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: Colors.red,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text('Inactive ($inactiveCount)'),
                                  ],
                                ),
                              ),
                            ],
                            onChanged: _filterByStatus,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Sort button
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.sort),
                      onSelected: (value) {
                        final parts = value.split('_');
                        _changeSorting(parts[0], parts[1]);
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'firstName_asc',
                          child: Text('First Name (A-Z)'),
                        ),
                        const PopupMenuItem(
                          value: 'firstName_desc',
                          child: Text('First Name (Z-A)'),
                        ),
                        const PopupMenuItem(
                          value: 'lastName_asc',
                          child: Text('Last Name (A-Z)'),
                        ),
                        const PopupMenuItem(
                          value: 'lastName_desc',
                          child: Text('Last Name (Z-A)'),
                        ),
                        const PopupMenuItem(
                          value: 'department_asc',
                          child: Text('Department (A-Z)'),
                        ),
                        const PopupMenuItem(
                          value: 'position_asc',
                          child: Text('Position (A-Z)'),
                        ),
                        const PopupMenuItem(
                          value: 'salary_desc',
                          child: Text('Salary (High to Low)'),
                        ),
                        const PopupMenuItem(
                          value: 'salary_asc',
                          child: Text('Salary (Low to High)'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Employee list
          Expanded(
            child: Consumer<EmployeeViewModel>(
              builder: (context, employeeViewModel, _) {
                if (employeeViewModel.isLoading &&
                    employeeViewModel.employees.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (employeeViewModel.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          employeeViewModel.errorMessage!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            employeeViewModel.getEmployees(
                              sortBy: _sortBy,
                              sortOrder: _sortOrder,
                              department: _selectedDepartment,
                            );
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (employeeViewModel.employees.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No employees found',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your search or filters',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }

                // Filter employees based on status
                final filteredEmployees = employeeViewModel.employees.where((
                  employee,
                ) {
                  if (_statusFilter == null) return true;
                  if (_statusFilter == 'active') return employee.isActive;
                  if (_statusFilter == 'inactive') return !employee.isActive;
                  return true;
                }).toList();

                if (filteredEmployees.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_search, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No employees found',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Try adjusting your search or filters',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: filteredEmployees.length,
                  itemBuilder: (context, index) {
                    final employee = filteredEmployees[index];
                    return _buildEmployeeCard(context, employee);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Consumer<AuthViewModel>(
        builder: (context, authViewModel, _) {
          final user = authViewModel.currentUser;
          if (user?.canManageEmployees == true) {
            return FloatingActionButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const EmployeeFormScreen(),
                  ),
                );
              },
              child: const Icon(Icons.add),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmployeeCard(BuildContext context, Employee employee) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(employee.firstName.substring(0, 1).toUpperCase()),
        ),
        title: Text(employee.fullName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${employee.position} • ${employee.department}'),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  employee.formattedSalary,
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: employee.isActive
                        ? Colors.green.withOpacity(0.1)
                        : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: employee.isActive ? Colors.green : Colors.red,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    employee.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      color: employee.isActive
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Consumer<AuthViewModel>(
          builder: (context, authViewModel, _) {
            final user = authViewModel.currentUser;
            if (user?.canManageEmployees == true) {
              return PopupMenuButton<String>(
                onSelected: (value) async {
                  switch (value) {
                    case 'view':
                      Navigator.of(context).pushNamed(
                        '/employee-detail',
                        arguments: {'employeeId': employee.id},
                      );
                      break;
                    case 'edit':
                      Navigator.of(context).pushNamed(
                        '/employee-form',
                        arguments: {'employeeId': employee.id},
                      );
                      break;
                    case 'delete':
                      _showDeleteConfirmation(context, employee);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: ListTile(
                      leading: Icon(Icons.visibility),
                      title: Text('View'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Edit'),
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete, color: Colors.red),
                      title: Text('Delete'),
                    ),
                  ),
                ],
              );
            }
            return IconButton(
              icon: const Icon(Icons.visibility),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => EmployeeFormScreen(employee: employee),
                ),
              ),
            );
          },
        ),
        onTap: () => Navigator.of(
          context,
        ).pushNamed('/employee-form', arguments: {'employeeId': employee.id}),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Employee employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Employee'),
        content: Text('Are you sure you want to delete ${employee.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final employeeViewModel = context.read<EmployeeViewModel>();
              final success = await employeeViewModel.deleteEmployee(
                employee.id!,
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Employee deleted successfully'
                          : 'Failed to delete employee',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
