import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../view_models/employee_view_model.dart';
import '../../models/employee.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/loading_button.dart';

class EmployeeFormScreen extends StatefulWidget {
  final String? employeeId; // null for add, non-null for edit
  final Employee? employee; // Employee object for editing

  const EmployeeFormScreen({super.key, this.employeeId, this.employee});

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>();

  // Personal Information Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  // Employment Information Controllers
  final _positionController = TextEditingController();
  final _salaryController = TextEditingController();

  // Address Controllers
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _countryController = TextEditingController();

  Department? _selectedDepartment;
  DateTime? _dateOfJoining;
  bool _isActive = true;

  bool get isEditMode => widget.employeeId != null || widget.employee != null;

  @override
  void initState() {
    super.initState();
    _countryController.text = 'India'; // Default country
    _dateOfJoining = DateTime.now(); // Default to today

    if (isEditMode) {
      if (widget.employee != null) {
        // Load from provided employee object
        _loadEmployeeData(widget.employee!);
      } else if (widget.employeeId != null) {
        // Load from API using employee ID
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final employeeViewModel = context.read<EmployeeViewModel>();
          employeeViewModel.getEmployeeById(widget.employeeId!);
        });
      }
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _positionController.dispose();
    _salaryController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipCodeController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  void _loadEmployeeData(Employee employee) {
    _firstNameController.text = employee.firstName;
    _lastNameController.text = employee.lastName;
    _emailController.text = employee.email;
    _phoneController.text = employee.phone;
    _positionController.text = employee.position;
    _salaryController.text = employee.salary.toString();
    _selectedDepartment = Department.fromString(employee.department);
    _dateOfJoining = employee.dateOfJoining;
    _isActive = employee.isActive;

    if (employee.address != null) {
      _streetController.text = employee.address!.street ?? '';
      _cityController.text = employee.address!.city ?? '';
      _stateController.text = employee.address!.state ?? '';
      _zipCodeController.text = employee.address!.zipCode ?? '';
      _countryController.text = employee.address!.country ?? 'India';
    }
  }

  void _populateFormWithEmployee(Employee employee) {
    _loadEmployeeData(employee);
  }

  Future<void> _saveEmployee() async {
    if (_formKey.currentState!.validate()) {
      final employeeViewModel = context.read<EmployeeViewModel>();

      final employeeData = {
        'firstName': _firstNameController.text.trim(),
        'lastName': _lastNameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'department': _selectedDepartment!.value,
        'position': _positionController.text.trim(),
        'salary': double.parse(_salaryController.text),
        'dateOfJoining': _dateOfJoining!.toIso8601String(),
        'isActive': _isActive,
        'address': {
          'street': _streetController.text.trim(),
          'city': _cityController.text.trim(),
          'state': _stateController.text.trim(),
          'zipCode': _zipCodeController.text.trim(),
          'country': _countryController.text.trim(),
        },
      };

      bool success;
      if (isEditMode) {
        final employeeId = widget.employeeId ?? widget.employee?.id;
        if (employeeId != null) {
          success = await employeeViewModel.updateEmployee(
            employeeId,
            employeeData,
          );
        } else {
          throw Exception('Employee ID not found for update');
        }
      } else {
        success = await employeeViewModel.createEmployee(employeeData);
      }

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isEditMode
                    ? 'Employee updated successfully'
                    : 'Employee created successfully',
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                employeeViewModel.errorMessage ??
                    (isEditMode
                        ? 'Failed to update employee'
                        : 'Failed to create employee'),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateOfJoining ?? DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _dateOfJoining) {
      setState(() {
        _dateOfJoining = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Employee' : 'Add Employee'),
      ),
      body: Consumer<EmployeeViewModel>(
        builder: (context, employeeViewModel, _) {
          // Populate form when employee data is loaded in edit mode
          if (isEditMode &&
              employeeViewModel.selectedEmployee != null &&
              _firstNameController.text.isEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _populateFormWithEmployee(employeeViewModel.selectedEmployee!);
            });
          }

          if (employeeViewModel.isLoading && isEditMode) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Personal Information Section
                  _buildSectionTitle('Personal Information'),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _firstNameController,
                    label: 'First Name',
                    prefixIcon: Icons.person,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter first name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _lastNameController,
                    label: 'Last Name',
                    prefixIcon: Icons.person,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter last name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _emailController,
                    label: 'Email',
                    prefixIcon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter email';
                      }
                      if (!RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      ).hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _phoneController,
                    label: 'Phone',
                    prefixIcon: Icons.phone,
                    keyboardType: TextInputType.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter phone number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Employment Information Section
                  _buildSectionTitle('Employment Information'),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<Department>(
                    value: _selectedDepartment,
                    decoration: InputDecoration(
                      labelText: 'Department',
                      prefixIcon: const Icon(Icons.business),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    items: Department.values.map((dept) {
                      return DropdownMenuItem(
                        value: dept,
                        child: Text(dept.value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedDepartment = value;
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Please select a department';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _positionController,
                    label: 'Position',
                    prefixIcon: Icons.work,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter position';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _salaryController,
                    label: 'Salary',
                    prefixIcon: Icons.attach_money,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter salary';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Please enter a valid number';
                      }
                      if (double.parse(value) <= 0) {
                        return 'Salary must be greater than 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Date of Joining
                  InkWell(
                    onTap: _selectDate,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Date of Joining',
                        prefixIcon: const Icon(Icons.calendar_today),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        _dateOfJoining != null
                            ? '${_dateOfJoining!.day}/${_dateOfJoining!.month}/${_dateOfJoining!.year}'
                            : 'Select date',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Active Status
                  SwitchListTile(
                    title: const Text('Active Employee'),
                    subtitle: Text(
                      _isActive ? 'Employee is active' : 'Employee is inactive',
                    ),
                    value: _isActive,
                    onChanged: (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                  ),
                  const SizedBox(height: 24),

                  // Address Information Section
                  _buildSectionTitle('Address Information'),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: _streetController,
                    label: 'Street Address',
                    prefixIcon: Icons.home,
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _cityController,
                          label: 'City',
                          prefixIcon: Icons.location_city,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          controller: _stateController,
                          label: 'State',
                          prefixIcon: Icons.map,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _zipCodeController,
                          label: 'ZIP Code',
                          prefixIcon: Icons.local_post_office,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomTextField(
                          controller: _countryController,
                          label: 'Country',
                          prefixIcon: Icons.public,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Save Button
                  LoadingButton(
                    onPressed: employeeViewModel.isLoading
                        ? null
                        : _saveEmployee,
                    isLoading: employeeViewModel.isLoading,
                    child: Text(
                      isEditMode ? 'Update Employee' : 'Add Employee',
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor,
      ),
    );
  }
}
