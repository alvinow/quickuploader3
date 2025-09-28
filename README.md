# QuickUploader

A secure, fast, and modern file upload/download platform with client-side encryption, built with NestJS backend and Flutter web frontend.

## 🚀 Features

### Security & Authentication
- **JWT Authentication** with refresh tokens and secure storage
- **Client-side Encryption** (AES-256-GCM) for enhanced file security
- **User-based Access Control** - users can only access their own files
- **Rate Limiting** (100 requests per minute) to prevent abuse
- **File Type Validation** and size limits for security

### File Management
- **Drag & Drop Upload** with chunked upload support for large files
- **Real-time Progress Tracking** with detailed upload statistics
- **File Organization** - star important files, move to trash, restore
- **Direct Download & Streaming** with range request support for large files
- **File Previews** for images and PDFs
- **Checksum Verification** to ensure file integrity

### User Experience
- **Responsive Design** - optimized for mobile, tablet, and desktop
- **Material Design 3** with light/dark theme support
- **Offline Capabilities** with progressive web app features
- **Real-time Updates** and notifications
- **Advanced Search** and filtering capabilities

### Developer Features
- **Full TypeScript** support for both backend and frontend
- **RESTful API** with comprehensive endpoint coverage
- **MongoDB** with Mongoose ODM for flexible data modeling
- **Modular Architecture** for easy maintenance and scaling
- **Docker Support** for consistent deployment environments

## 🏗️ Architecture

```
quickuploader/
├── dev/
│   ├── server/                     # NestJS Backend Server
│   │   ├── src/
│   │   │   ├── auth/              # Authentication module (JWT, guards)
│   │   │   ├── upload/            # File upload handling
│   │   │   ├── download/          # File download & streaming
│   │   │   ├── files/             # File management operations
│   │   │   ├── schemas/           # MongoDB schemas (User, File)
│   │   │   ├── config/            # Configuration management
│   │   │   ├── common/            # Shared utilities & decorators
│   │   │   └── main.ts           # Application entry point
│   │   ├── .env                   # Environment configuration
│   │   └── package.json          # Backend dependencies
│   │
│   └── client/
│       └── flutter_web/          # Flutter Web Client
│           ├── lib/
│           │   ├── features/
│           │   │   ├── auth/      # Authentication UI & state
│           │   │   ├── upload/    # Upload UI & progress tracking
│           │   │   ├── files/     # File management interface
│           │   │   └── download/  # Download management
│           │   ├── core/
│           │   │   ├── config/    # App configuration
│           │   │   ├── models/    # Data models
│           │   │   ├── services/  # API communication
│           │   │   └── utils/     # Utilities & encryption
│           │   ├── screens/       # Main app screens
│           │   ├── widgets/       # Reusable UI components
│           │   └── main.dart     # Flutter app entry point
│           ├── assets/            # Images, icons, config files
│           └── pubspec.yaml      # Flutter dependencies
│
├── prd/                          # Production deployment files
├── test/                         # Test files and configurations
└── README.md                     # This file
```

## 🛠️ Technology Stack

### Backend (NestJS)
- **Framework**: NestJS with TypeScript
- **Database**: MongoDB with Mongoose ODM
- **Authentication**: JWT with bcrypt password hashing
- **File Storage**: Local filesystem with configurable paths
- **Security**: Helmet, rate limiting, input validation
- **API Documentation**: RESTful endpoints with comprehensive error handling

### Frontend (Flutter Web)
- **Framework**: Flutter 3.16+ with Dart 3.0+
- **State Management**: Provider pattern for scalable state handling
- **UI Framework**: Material Design 3 with custom theming
- **HTTP Client**: Dio with interceptors for auth and error handling
- **Security**: Client-side AES-256-GCM encryption
- **Storage**: Secure storage for tokens and user preferences
- **Responsive**: Adaptive UI for all screen sizes

## 📦 Quick Start

### Prerequisites

- **Node.js** 16+ and npm/yarn
- **MongoDB** (local or remote connection)
- **Flutter SDK** 3.16+ with web support enabled

### 1. Backend Setup

```bash
# Navigate to server directory
cd dev/server

# Install dependencies
npm install

# Configure environment variables
cp .env.example .env
# Edit .env with your database and JWT settings

# Start development server
npm run start:dev
```

### 2. Frontend Setup

```bash
# Navigate to Flutter client directory
cd dev/client/flutter_web

# Install Flutter dependencies
flutter pub get

# Configure app settings
# Edit assets/config/app_config.json with your server URL

# Start development server
flutter run -d chrome --web-port 8080
```

### 3. Access the Application

- **Frontend**: http://localhost:8080
- **Backend API**: http://localhost:3000
- **API Health Check**: http://localhost:3000/api/health

## 📚 API Documentation

### Authentication Endpoints
```bash
POST /api/auth/register     # Register new user
POST /api/auth/login        # User login
POST /api/auth/refresh      # Refresh JWT token
POST /api/auth/logout       # User logout
GET  /api/auth/profile      # Get user profile
```

### File Upload Endpoints
```bash
POST /api/upload            # Upload file(s)
GET  /api/upload            # List user's files
GET  /api/upload/:id        # Get file details
DELETE /api/upload/:id      # Delete file
PATCH /api/upload/:id/star  # Star/unstar file
```

### File Management Endpoints
```bash
GET  /api/files             # List files with filters
GET  /api/files/starred     # Get starred files
GET  /api/files/trash       # Get trashed files
PATCH /api/files/:id/trash  # Move file to trash
PATCH /api/files/:id/restore # Restore file from trash
PATCH /api/files/:id/rename # Rename file
```

### Download Endpoints
```bash
GET  /api/download/:id       # Download file
GET  /api/download/:id/stream # Stream file (with range support)
GET  /api/download/:id/info  # Get file information
GET  /api/download/:id/preview # Get file preview (images/PDFs)
```

## 🔧 Configuration

### Backend Configuration (.env)
```bash
# Database
MONGODB_URI=mongodb://localhost:27017/quickuploader

# JWT Security
JWT_SECRET=your-super-secret-jwt-key-here
JWT_EXPIRE_TIME=24h
REFRESH_TOKEN_EXPIRE_TIME=7d

# Server
PORT=3000
NODE_ENV=development

# File Storage
UPLOAD_DEST=./uploads
MAX_FILE_SIZE=100MB
ALLOWED_FILE_TYPES=jpg,jpeg,png,pdf,doc,docx,txt

# Security
RATE_LIMIT_WINDOW=15 # minutes
RATE_LIMIT_MAX=100   # requests per window
```

### Frontend Configuration (assets/config/app_config.json)
```json
{
  "serverUrl": "http://localhost:3000",
  "appName": "QuickUploader",
  "primaryColor": "#2563EB",
  "encryption": {
    "enabled": true,
    "algorithm": "AES-256-GCM"
  },
  "upload": {
    "chunkSize": 1048576,
    "maxFileSize": 104857600,
    "allowedTypes": ["jpg", "jpeg", "png", "pdf", "doc", "docx", "txt"]
  }
}
```

## 🚀 Development

### Backend Development
```bash
cd dev/server

# Development with hot reload
npm run start:dev

# Build for production
npm run build

# Run tests
npm run test

# Lint code
npm run lint
```

### Frontend Development
```bash
cd dev/client/flutter_web

# Development with hot reload
flutter run -d chrome

# Build for production
flutter build web

# Run tests
flutter test

# Analyze code
flutter analyze
```

## 📱 Usage Examples

### Register a New User
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "securePassword123",
    "name": "John Doe"
  }'
```

### Upload a File
```bash
curl -X POST http://localhost:3000/api/upload \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -F "file=@/path/to/document.pdf" \
  -F "encrypted=true"
```

### Download a File
```bash
curl -X GET http://localhost:3000/api/download/FILE_ID \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  --output downloaded_document.pdf
```

### Stream Large File with Range Support
```bash
curl -X GET http://localhost:3000/api/download/FILE_ID/stream \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -H "Range: bytes=0-1023" \
  --output partial_download.pdf
```

## 🔒 Security Features

- **Client-side Encryption**: Files are encrypted before upload using AES-256-GCM
- **JWT Authentication**: Secure token-based authentication with refresh tokens
- **Rate Limiting**: Prevents brute force attacks and API abuse
- **Input Validation**: Comprehensive validation of all user inputs
- **File Type Validation**: Restricts file types to prevent malicious uploads
- **Access Control**: Users can only access their own files
- **Secure Headers**: Helmet.js implementation for security headers
- **Password Hashing**: bcrypt with salt for secure password storage

## 🏭 Production Deployment

### Backend Deployment
```bash
# Build the application
npm run build

# Set production environment variables
export NODE_ENV=production
export MONGODB_URI=your_production_mongodb_uri
export JWT_SECRET=your_production_jwt_secret

# Start production server
npm run start:prod
```

### Frontend Deployment
```bash
# Build for production
flutter build web --release

# Deploy the web/ directory to your web server
# Configure app_config.json for production API URL
```

### Docker Deployment
```bash
# Build and run with Docker Compose
docker-compose up -d

# Scale services if needed
docker-compose up -d --scale api=3
```

## 🧪 Testing

### Backend Tests
```bash
cd dev/server

# Run unit tests
npm run test

# Run e2e tests
npm run test:e2e

# Run test coverage
npm run test:cov
```

### Frontend Tests
```bash
cd dev/client/flutter_web

# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Generate test coverage
flutter test --coverage
```

## 📊 Performance

- **Backend**: Handles 1000+ concurrent uploads with clustering
- **Frontend**: Optimized for 60fps with efficient widget rebuilds
- **File Upload**: Chunked uploads for files up to 100MB+
- **Memory Usage**: Minimal memory footprint with streaming downloads
- **Load Times**: Sub-2 second initial page load
- **Mobile Performance**: Responsive design works smoothly on mobile devices

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/amazing-feature`
3. Commit your changes: `git commit -m 'Add amazing feature'`
4. Push to the branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

### Code Style
- **Backend**: ESLint + Prettier for TypeScript
- **Frontend**: Dart formatter + Flutter lints
- **Commits**: Conventional commit format
- **Testing**: Write tests for new features

## 📝 License

This project is licensed under the ISC License - see the [LICENSE](LICENSE) file for details.

## 🐛 Troubleshooting

### Common Issues

**Backend won't start:**
- Check MongoDB connection
- Verify environment variables
- Ensure port 3000 is available

**Frontend build fails:**
- Run `flutter clean && flutter pub get`
- Check Flutter version (3.16+ required)
- Verify web support: `flutter config --enable-web`

**File upload fails:**
- Check file size limits
- Verify authentication token
- Ensure upload directory permissions

**CORS errors:**
- Configure backend CORS settings
- Check frontend server URL configuration
- Verify API endpoint URLs

### Performance Issues
- **Slow uploads**: Increase chunk size in config
- **Memory issues**: Monitor large file handling
- **UI lag**: Check widget rebuild optimization

## 📞 Support

- **Documentation**: Check component-specific READMEs in `dev/server/` and `dev/client/flutter_web/`
- **Issues**: Open GitHub issues for bugs and feature requests
- **Discussions**: Use GitHub Discussions for questions and ideas

## 🗺️ Roadmap

- [ ] **Mobile Apps**: Native iOS and Android apps
- [ ] **Cloud Storage**: Integration with AWS S3, Google Cloud Storage
- [ ] **Real-time Collaboration**: WebSocket-based file sharing
- [ ] **Advanced Encryption**: End-to-end encryption with key management
- [ ] **API Documentation**: OpenAPI/Swagger integration
- [ ] **Analytics**: Usage analytics and performance monitoring
- [ ] **Plugins**: Plugin system for custom file processors