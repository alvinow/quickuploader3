# QuickUploader Flutter Web Client

A modern, responsive web client for the QuickUploader file management system built with Flutter.

## Features

- **🔐 Authentication**: Secure login and registration with JWT tokens
- **📁 File Upload**: Drag & drop or click to upload multiple files
- **⬇️ File Download**: Direct download with browser integration
- **📊 Progress Tracking**: Real-time upload progress with retry functionality
- **🔍 File Management**: Search, sort, and manage uploaded files
- **📱 Responsive Design**: Works seamlessly on desktop, tablet, and mobile
- **🎨 Modern UI**: Clean Material Design 3 interface with dark mode support

## Technology Stack

- **Framework**: Flutter Web
- **State Management**: Provider
- **HTTP Client**: Dio with interceptors
- **UI Framework**: Material Design 3
- **Responsive Design**: ResponsiveFramework
- **Secure Storage**: flutter_secure_storage
- **File Handling**: file_picker

## Prerequisites

- Flutter SDK (3.1.0 or higher)
- Dart SDK
- Web browser with modern JavaScript support

## Installation

1. Navigate to the client directory:
```bash
cd dev/client/flutter_web
```

2. Install dependencies:
```bash
flutter pub get
```

3. Generate model files:
```bash
dart run build_runner build
```

4. Run the application:
```bash
flutter run -d chrome
```

## Configuration

Update the server URL in `lib/core/constants/app_constants.dart`:

```dart
static const String baseUrl = 'http://localhost:3000/api';
```

## Project Structure

```
lib/
├── core/                   # Core functionality
│   ├── constants/          # App constants and configuration
│   ├── network/            # HTTP client and networking
│   └── storage/            # Secure storage utilities
├── features/               # Feature modules
│   ├── auth/               # Authentication
│   │   ├── models/         # User models
│   │   ├── providers/      # Auth state management
│   │   ├── screens/        # Login/register screens
│   │   └── services/       # Auth API services
│   ├── files/              # File management
│   │   ├── models/         # File models
│   │   ├── providers/      # File state management
│   │   ├── services/       # File API services
│   │   └── widgets/        # File-related widgets
│   └── upload/             # File upload
│       ├── providers/      # Upload state management
│       ├── services/       # Upload API services
│       └── widgets/        # Upload-related widgets
├── screens/                # Main application screens
├── shared/                 # Shared widgets and utilities
│   ├── widgets/            # Reusable UI components
│   └── utils/              # Utility functions
└── main.dart               # Application entry point
```

## Key Components

### Authentication
- JWT-based authentication with automatic token refresh
- Secure storage for tokens and user data
- Login and registration forms with validation

### File Upload
- Multiple file selection with drag & drop support
- Progress tracking for each file
- Retry mechanism for failed uploads
- File type and size validation

### File Management
- Grid and list views for uploaded files
- Search and filtering capabilities
- Sort by name, date, or size
- File download and deletion

### Responsive Design
- Mobile-first approach with responsive breakpoints
- Adaptive layouts for different screen sizes
- Touch-friendly interface for mobile devices

## API Integration

The client integrates with the NestJS backend through RESTful APIs:

- `POST /auth/login` - User authentication
- `POST /auth/register` - User registration
- `POST /upload` - File upload with progress
- `GET /upload` - List user files
- `GET /download/:id` - Download file
- `DELETE /upload/:id` - Delete file

## Build for Production

1. Build the web app:
```bash
flutter build web
```

2. Deploy the `build/web` directory to your web server.

## Development

### Adding New Features

1. Create feature modules in the `features/` directory
2. Follow the existing pattern: models, providers, services, widgets
3. Update the main app to include new providers and routes

### State Management

The app uses Provider for state management with the following providers:
- `AuthProvider`: Authentication state
- `FileProvider`: File management state  
- `UploadProvider`: Upload progress and state

### HTTP Client

Dio client with automatic:
- JWT token injection
- Token refresh on 401 errors
- Request/response logging
- Error handling

## Testing

Run tests with:
```bash
flutter test
```

## Troubleshooting

### CORS Issues
Ensure the backend server has proper CORS configuration for web clients.

### File Upload Limits
Check both client-side (50MB) and server-side file size limits.

### Authentication Issues
Verify JWT token storage and refresh mechanism is working properly.

## Contributing

1. Follow Flutter style guidelines
2. Add appropriate error handling
3. Include loading states for async operations
4. Test on multiple screen sizes
5. Update documentation for new features