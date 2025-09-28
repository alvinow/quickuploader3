# Configuration System Documentation

## Overview

The QuickUploader Flutter web application uses a dynamic, environment-specific configuration system that avoids hardcoded URLs and ports. This system automatically adapts to different deployment environments.

## Configuration Architecture

### 1. Environment-Specific Config Files

#### Development Configuration
- **File**: `assets/config/app_config.development.json`
- **Base URL**: `http://localhost:3001/api` (hardcoded for dev)
- **Features**: Debug mode enabled, detailed error reporting

#### Production Configuration
- **File**: `assets/config/app_config.production.json`
- **Base URL**: `${API_BASE_URL}` (dynamic placeholder)
- **Features**: Optimized for performance, production analytics enabled

#### Fallback Configuration
- **File**: `assets/config/app_config.json` (original)
- **Purpose**: Used when environment-specific configs are unavailable

### 2. Dynamic URL Resolution

The production configuration uses smart URL detection:

```dart
// For production builds, if API_BASE_URL is not provided:
final currentOrigin = Uri.base.origin; // e.g., "https://myapp.com"
baseUrl = "$currentOrigin/api";        // becomes "https://myapp.com/api"
```

### 3. Configuration Loading Flow

```dart
// 1. Determine environment (defaults to 'development')
environment = const String.fromEnvironment('ENVIRONMENT', defaultValue: 'development');

// 2. Load environment-specific config
configPath = 'assets/config/app_config.$environment.json';

// 3. Apply dynamic URL resolution for production
if (environment == 'production') {
  _processEnvironmentVariables(configJson);
}
```

## Build Script Integration

### Development Builds
```bash
flutter run -d web-server --web-port=3000
# Uses development config automatically
```

### Production Builds
```bash
# All production scripts now include environment flag
flutter build web --release --dart-define=ENVIRONMENT=production
```

Updated build scripts:
- `build-production.sh/bat`
- `build-and-run-production.sh/bat`
- `quick-build-and-run.sh/bat`

## Backend Configuration

### Environment Variables
The NestJS backend uses environment-driven configuration:

```typescript
// src/config/configuration.ts
port: parseInt(process.env.PORT, 10) || 3000,
cors: {
  origins: process.env.CORS_ORIGINS?.split(',') || [
    'http://localhost:3000',
    'http://localhost:3002',
    'http://localhost:3003',
    // ... multiple dev ports supported
  ],
}
```

### Dynamic Port Support
The backend automatically reads the `PORT` environment variable, making it deployment-flexible.

## Usage Examples

### Development
```bash
# Backend (terminal 1)
cd dev/server
PORT=3001 npm run start:dev

# Frontend (terminal 2)
cd dev/client/flutter_web
flutter run -d web-server --web-port=3000
```

### Production Deployment
```bash
# Build with environment-specific config
./build-and-run-production.sh  # or .bat on Windows

# The built app will automatically detect the current domain
# and connect to {current-domain}/api
```

### Custom API URL (Optional)
```bash
# Provide custom API URL at build time
flutter build web --release \
  --dart-define=ENVIRONMENT=production \
  --dart-define=API_BASE_URL=https://api.myapp.com/api
```

## Configuration Properties

### API Configuration
- `baseUrl`: Backend API endpoint
- `timeout`: Request timeout settings
- `retries`: Retry mechanism configuration

### Upload Configuration
- `maxFileSize`: Global file size limit
- `typeLimits`: File type-specific limits
- `allowedFileTypes`: Permitted MIME types
- `allowedExtensions`: Permitted file extensions

### UI Configuration
- `theme`: Color schemes and dark mode
- `responsive`: Breakpoint definitions
- `fileList`: List view preferences

### Feature Flags
- `enableFileSharing`: File sharing capabilities
- `enableBulkOperations`: Bulk file operations
- `enableFilePreview`: File preview functionality

## Deployment Benefits

✅ **No Hardcoded URLs**: Automatically adapts to deployment environment
✅ **Environment Separation**: Clear dev/prod configuration boundaries
✅ **Flexible Backend Ports**: Supports any backend port via environment variables
✅ **Docker/Container Ready**: Works in containerized environments
✅ **CDN Compatible**: Can be deployed to static hosting with dynamic API detection

## Troubleshooting

### Common Issues

1. **Config File Not Found**
   - Falls back to default `app_config.json`
   - Check file naming and path

2. **Wrong API URL in Production**
   - Verify `ENVIRONMENT=production` is set during build
   - Check if custom `API_BASE_URL` is needed

3. **CORS Issues**
   - Ensure backend CORS origins include frontend URL
   - Check backend configuration environment variables

### Debug Configuration
```dart
// Add to app for debugging
print('Environment: ${AppConfig.instance.environment}');
print('Base URL: ${AppConfig.instance.baseUrl}');
print('Debug Info: ${AppConfig.instance.getDebugInfo()}');
```