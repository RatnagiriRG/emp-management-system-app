# Employee Management System - Flutter App

A comprehensive employee management system built with Flutter using MVVM architecture, Dio for HTTP requests, and integration with a Node.js backend.

## Features

- **Authentication & Authorization**: JWT-based login/register with role-based access (Admin, HR, Manager, Employee)
- **Employee Management**: Complete CRUD operations for employee data
- **Dashboard**: Statistics and overview for authorized users
- **Search & Filter**: Advanced search and filtering capabilities
- **Responsive Design**: Works on various screen sizes
- **Secure Storage**: Token management with flutter_secure_storage
- **Error Handling**: Comprehensive error handling and user feedback

## Architecture

This app follows the **MVVM (Model-View-ViewModel)** architecture pattern:

```
lib/
├── models/              # Data models and API response models
├── views/               # UI screens and widgets
├── view_models/         # Business logic and state management
├── repositories/        # Data access layer
├── services/           # HTTP client and external services
└── utils/              # Constants, routing, and utilities
```

### Key Components

- **Models**: JSON serializable data classes for API communication
- **Views**: Flutter UI screens organized by feature
- **ViewModels**: State management using Provider package
- **Repositories**: API communication layer using Dio
- **Services**: Centralized HTTP client with interceptors

## Backend Integration

This app is designed to work with the Employee Management System API built with Node.js, Express, and MongoDB.

### API Base URL Configuration

Update the base URL in `lib/utils/constants.dart`:

```dart
static const String baseUrl = 'http://your-backend-url:5000/api';
```

For local development:
```dart
static const String baseUrl = 'http://localhost:5000/api';
```

## Setup Instructions

### Prerequisites

- Flutter SDK (>= 3.8.1)
- Dart SDK
- Android Studio / VS Code
- Employee Management System backend running

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd copilot_task_employee_management_system
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate model files**
   ```bash
   flutter packages pub run build_runner build
   ```

4. **Configure backend URL**
   - Update `baseUrl` in `lib/utils/constants.dart`
   - Ensure your backend server is running

5. **Run the app**
   ```bash
   flutter run
   ```

## Dependencies

### Core Dependencies
- **flutter**: UI framework
- **provider**: State management
- **dio**: HTTP client
- **go_router**: Navigation and routing
- **flutter_secure_storage**: Secure token storage

### Development Dependencies
- **json_annotation**: JSON serialization annotations
- **json_serializable**: Code generation for JSON
- **build_runner**: Code generation runner

### Supporting Dependencies
- **intl**: Date formatting and internationalization
- **validators**: Form validation utilities
- **flutter_svg**: SVG icon support

## User Roles & Permissions

The app supports four user roles with different access levels:

### Admin
- Full system access
- Manage all users and employees
- View all statistics

### HR
- Manage employees
- View employee statistics
- Limited user management

### Manager
- View employees in their department
- Limited employee management
- Department-specific access

### Employee
- View own profile and data only
- Read-only access to personal information

## Key Features

### Authentication Flow
1. **Login Screen**: Username/email and password authentication
2. **Register Screen**: New user registration with role selection
3. **Auto-login**: Automatic authentication check on app start
4. **Token Management**: Automatic token refresh and secure storage

### Employee Management
1. **Employee List**: Paginated list with search and filter options
2. **Employee Details**: Comprehensive view of employee information
3. **Add/Edit Employee**: Form-based employee data management
4. **Delete Employee**: Soft delete with confirmation dialog

### Dashboard
1. **Welcome Section**: Personalized greeting with user info
2. **Quick Actions**: Role-based action buttons
3. **Statistics**: Employee count, salary averages, department breakdown
4. **Navigation**: Easy access to main features

## API Integration

The app integrates with the following API endpoints:

### Authentication
- `POST /auth/login` - User login
- `POST /auth/register` - User registration
- `POST /auth/logout` - User logout
- `GET /auth/profile` - Get user profile

### Employee Management
- `GET /employees` - Get employees (with pagination)
- `POST /employees` - Create employee
- `GET /employees/:id` - Get employee by ID
- `PUT /employees/:id` - Update employee
- `DELETE /employees/:id` - Delete employee
- `GET /employees/search` - Search employees
- `GET /employees/statistics` - Get employee statistics

## Error Handling

The app includes comprehensive error handling:

- **Network Errors**: Connection timeouts and network issues
- **HTTP Errors**: Proper handling of 4xx and 5xx status codes
- **Validation Errors**: Form validation with user-friendly messages
- **Authentication Errors**: Token expiry and unauthorized access
- **User Feedback**: Snackbars and error dialogs for user information

## Security Features

- **JWT Token Management**: Secure storage and automatic refresh
- **Role-based Access Control**: UI elements based on user permissions
- **Input Validation**: Comprehensive form validation
- **Secure HTTP**: HTTPS support and secure headers
- **Auto-logout**: Automatic logout on token expiry

## Development Guidelines

### Adding New Features
1. Create models in `lib/models/`
2. Add repository methods in `lib/repositories/`
3. Implement view models in `lib/view_models/`
4. Create UI screens in `lib/views/`
5. Update routing in `lib/utils/app_router.dart`

### Code Generation
After modifying models with `@JsonSerializable()`:
```bash
flutter packages pub run build_runner build
```

### Testing
```bash
flutter test
flutter analyze
```

## Configuration

### Environment Variables
Update these constants in `lib/utils/constants.dart`:

```dart
class ApiConstants {
  static const String baseUrl = 'YOUR_API_BASE_URL';
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;
}
```

### Theming
The app uses Material 3 design with customizable themes in `lib/main.dart`.

## Troubleshooting

### Common Issues

1. **Build errors after model changes**
   ```bash
   flutter packages pub run build_runner clean
   flutter packages pub run build_runner build
   ```

2. **Network connection issues**
   - Check backend URL configuration
   - Ensure backend server is running
   - Verify network connectivity

3. **Authentication issues**
   - Clear app data to reset stored tokens
   - Check backend authentication endpoints

## Contributing

1. Fork the repository
2. Create a feature branch
3. Follow the existing code structure
4. Add tests for new features
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
# emp-management-system-app
