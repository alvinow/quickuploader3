# Configuration Guide

## Overview
The Flutter web client uses a JSON configuration file located at `assets/config/app_config.json` to manage all application settings. This allows easy customization without code changes.

## Configuration File Location
`assets/config/app_config.json`

## Configuration Sections

### App Configuration
```json
"app": {
  "name": "QuickUploader",
  "version": "1.0.0", 
  "environment": "development"
}
```

### API Configuration
```json
"api": {
  "baseUrl": "http://localhost:3000/api",
  "timeout": {
    "connect": 30000,
    "receive": 30000,
    "send": 600000
  },
  "retries": {
    "maxAttempts": 3,
    "backoffDelay": 1000
  }
}
```
- **baseUrl**: Backend API endpoint
- **timeout**: Connection timeouts in milliseconds
- **retries**: Retry configuration for failed requests

### Upload Configuration
```json
"upload": {
  "maxFileSize": 52428800,
  "maxFileSizeMB": 50,
  "allowedFileTypes": ["image/jpeg", "image/png", ...],
  "allowedExtensions": ["jpg", "png", "pdf", ...],
  "chunkSize": 5242880,
  "chunkSizeMB": 5,
  "enableChunkedUpload": true,
  "enableProgressTracking": true,
  "enableRetry": true,
  "maxRetryAttempts": 3
}
```
- **maxFileSize**: Maximum file size in bytes
- **allowedFileTypes**: MIME types allowed for upload
- **allowedExtensions**: File extensions allowed for upload
- **chunkSize**: Size of upload chunks in bytes
- **enableChunkedUpload**: Enable/disable chunked uploads

### UI Theme Configuration
```json
"ui": {
  "theme": {
    "primaryColor": "#2563EB",
    "enableDarkMode": true,
    "defaultTheme": "system"
  }
}
```
- **primaryColor**: Primary color in hex format
- **enableDarkMode**: Enable dark mode support
- **defaultTheme**: "light", "dark", or "system"

### Security Configuration
```json
"security": {
  "enableCSRFProtection": true,
  "tokenRefreshThreshold": 300000,
  "sessionTimeout": 86400000,
  "enableSecureStorage": true
}
```

### Feature Flags
```json
"features": {
  "enableFileSharing": false,
  "enableFileVersioning": false,
  "enableBulkOperations": true,
  "enableFilePreview": true
}
```

## Common Customizations

### Change Backend URL
Update the `baseUrl` in the API configuration:
```json
"api": {
  "baseUrl": "https://your-api-domain.com/api"
}
```

### Modify File Upload Limits
Update the upload configuration:
```json
"upload": {
  "maxFileSize": 104857600,
  "maxFileSizeMB": 100,
  "allowedFileTypes": ["image/jpeg", "application/pdf"],
  "allowedExtensions": ["jpg", "pdf"]
}
```

### Change App Theme
Update the theme configuration:
```json
"ui": {
  "theme": {
    "primaryColor": "#ff5722",
    "defaultTheme": "dark"
  }
}
```

## After Making Changes
1. Save the `app_config.json` file
2. Restart the Flutter application
3. Configuration changes will be applied automatically

## Accessing Configuration in Code
Use the `AppConfig` singleton to access configuration values:
```dart
// Get API base URL
String baseUrl = AppConfig.instance.baseUrl;

// Check file size limit
bool isValid = AppConfig.instance.isFileSizeValid(fileSize);

// Get formatted file size limit
String limit = AppConfig.instance.getMaxFileSizeFormatted();
```