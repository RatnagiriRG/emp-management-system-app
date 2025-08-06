import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../view_models/auth_view_model.dart';
import '../../view_models/employee_view_model.dart';

class EmployeeDetailScreen extends StatefulWidget {
  final String employeeId;

  const EmployeeDetailScreen({super.key, required this.employeeId});

  @override
  State<EmployeeDetailScreen> createState() => _EmployeeDetailScreenState();
}

class _EmployeeDetailScreenState extends State<EmployeeDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final employeeViewModel = context.read<EmployeeViewModel>();
      employeeViewModel.getEmployeeById(widget.employeeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Details'),
        actions: [
          Consumer<AuthViewModel>(
            builder: (context, authViewModel, _) {
              final user = authViewModel.currentUser;
              if (user?.canManageEmployees == true) {
                return PopupMenuButton<String>(
                  onSelected: (value) async {
                    switch (value) {
                      case 'edit':
                        // TODO: Implement edit functionality
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Edit feature coming soon'),
                          ),
                        );
                        break;
                      case 'delete':
                        _showDeleteConfirmation(context);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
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
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<EmployeeViewModel>(
        builder: (context, employeeViewModel, _) {
          if (employeeViewModel.isLoading) {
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
                      employeeViewModel.getEmployeeById(widget.employeeId);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final employee = employeeViewModel.selectedEmployee;
          if (employee == null) {
            return const Center(child: Text('Employee not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header card with basic info
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 40,
                          child: Text(
                            employee.firstName.substring(0, 1).toUpperCase(),
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                employee.fullName,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                employee.position,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      color: Theme.of(context).primaryColor,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                employee.department,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: employee.isActive
                                      ? Colors.green
                                      : Colors.red,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  employee.isActive ? 'Active' : 'Inactive',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Personal Information
                _buildSectionCard(context, 'Personal Information', [
                  _buildInfoRow('Employee ID', employee.employeeId ?? 'N/A'),
                  _buildInfoRow('Email', employee.email),
                  _buildInfoRow('Phone', employee.phone),
                  _buildInfoRow(
                    'Date of Joining',
                    DateFormat('MMM dd, yyyy').format(employee.dateOfJoining),
                  ),
                ]),
                const SizedBox(height: 16),

                // Employment Information
                _buildSectionCard(context, 'Employment Information', [
                  _buildInfoRow('Department', employee.department),
                  _buildInfoRow('Position', employee.position),
                  _buildInfoRow('Salary', employee.formattedSalary),
                  _buildInfoRow(
                    'Status',
                    employee.isActive ? 'Active' : 'Inactive',
                  ),
                ]),
                const SizedBox(height: 16),

                // Address Information
                if (employee.address != null)
                  _buildSectionCard(context, 'Address Information', [
                    if (employee.address!.street != null)
                      _buildInfoRow('Street', employee.address!.street!),
                    if (employee.address!.city != null)
                      _buildInfoRow('City', employee.address!.city!),
                    if (employee.address!.state != null)
                      _buildInfoRow('State', employee.address!.state!),
                    if (employee.address!.zipCode != null)
                      _buildInfoRow('ZIP Code', employee.address!.zipCode!),
                    if (employee.address!.country != null)
                      _buildInfoRow('Country', employee.address!.country!),
                  ]),
                const SizedBox(height: 16),

                // System Information
                _buildSectionCard(context, 'System Information', [
                  _buildInfoRow(
                    'Created At',
                    DateFormat('MMM dd, yyyy HH:mm').format(employee.createdAt),
                  ),
                  _buildInfoRow(
                    'Updated At',
                    DateFormat('MMM dd, yyyy HH:mm').format(employee.updatedAt),
                  ),
                ]),
              ],
            ),
          );
        },
      ),
      floatingActionButton: Consumer<AuthViewModel>(
        builder: (context, authViewModel, _) {
          final user = authViewModel.currentUser;
          if (user?.canManageEmployees == true) {
            return FloatingActionButton(
              onPressed: () =>
                  // TODO: Implement edit functionality
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Edit feature coming soon')),
                  ),
              child: const Icon(Icons.edit),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSectionCard(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    final employeeViewModel = context.read<EmployeeViewModel>();
    final employee = employeeViewModel.selectedEmployee;

    if (employee == null) return;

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
              final success = await employeeViewModel.deleteEmployee(
                employee.id!,
              );
              if (mounted) {
                if (success) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Employee deleted successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to delete employee'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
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
