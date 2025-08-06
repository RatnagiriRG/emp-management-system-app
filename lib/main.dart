import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/dio_service.dart';
import 'view_models/auth_view_model.dart';
import 'view_models/employee_view_model.dart';
import 'utils/auth_wrapper.dart';
import 'views/auth/login_screen.dart';
import 'views/auth/register_screen.dart';
import 'views/employees/dashboard_screen.dart';
import 'views/employees/employee_list_screen.dart';
import 'views/employees/employee_detail_screen.dart';
import 'views/employees/employee_form_screen.dart';
import 'views/profile/profile_screen.dart';

void main() {
  // Initialize Dio service
  DioService().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => EmployeeViewModel()),
      ],
      child: MaterialApp(
        title: 'Employee Management System',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
          cardTheme: const CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/register': (context) => const RegisterScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/employees': (context) => const EmployeeListScreen(),
          '/employee-detail': (context) {
            final args =
                ModalRoute.of(context)?.settings.arguments
                    as Map<String, dynamic>?;
            final employeeId = args?['employeeId'] as String? ?? '';
            return EmployeeDetailScreen(employeeId: employeeId);
          },
          '/employee-form': (context) {
            final args =
                ModalRoute.of(context)?.settings.arguments
                    as Map<String, dynamic>?;
            final employeeId = args?['employeeId'] as String?;
            return EmployeeFormScreen(employeeId: employeeId);
          },
          '/profile': (context) => const ProfileScreen(),
        },
      ),
    );
  }
}
