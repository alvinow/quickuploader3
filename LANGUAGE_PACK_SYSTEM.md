# QuickUploader Language Pack System 🌐

A comprehensive internationalization (i18n) system that enables dynamic language switching from the backend for the QuickUploader application.

## 🎯 Features

### Backend Features
- **Dynamic Language Pack Delivery**: REST API endpoints for language pack management
- **Multi-language Support**: Support for 8+ languages (English, Spanish, French, German, Japanese, Korean, Chinese)
- **Version Control**: Language pack versioning with cache invalidation
- **Fallback Support**: Automatic fallback to English for missing translations
- **Database Storage**: MongoDB integration for language pack persistence
- **File System Cache**: JSON file storage for performance optimization
- **Admin Management**: CRUD operations for language pack administration

### Frontend Features
- **Dynamic Loading**: Real-time language pack loading from backend
- **Smart Caching**: Client-side caching with version checking
- **UI Components**: Multiple language selector components (dropdown, modal, bottom sheet)
- **State Management**: Provider pattern integration with app-wide state
- **Pluralization Support**: Handle singular/plural forms for different languages
- **Namespace Organization**: Organized translation keys by feature domains

## 🏗️ Architecture

### Backend Structure
```
dev/server/src/language-pack/
├── language-pack.controller.ts    # REST API endpoints
├── language-pack.service.ts       # Business logic and file management
├── language-pack.module.ts        # NestJS module configuration
├── dto/
│   └── language-pack.dto.ts       # Data transfer objects and validation
├── schemas/
│   └── language-pack.schema.ts    # MongoDB schema definition
└── packs/                         # JSON language pack files
    ├── en.json                    # English (default)
    ├── es.json                    # Spanish
    ├── fr.json                    # French
    ├── de.json                    # German
    ├── ja.json                    # Japanese
    ├── ko.json                    # Korean
    ├── zh-CN.json                 # Chinese Simplified
    └── zh-TW.json                 # Chinese Traditional
```

### Frontend Structure
```
dev/client/flutter_web/lib/
├── core/i18n/
│   ├── localization_service.dart     # Core localization logic
│   └── localization_provider.dart    # State management provider
├── shared/widgets/
│   └── language_selector.dart        # UI components for language selection
└── screens/
    └── settings_screen.dart          # Settings with language options
```

## 🚀 API Endpoints

### Public Endpoints (No Authentication Required)

#### Get Available Languages
```http
GET /api/language-pack/available

Response:
{
  "success": true,
  "data": [
    {
      "code": "en",
      "name": "English",
      "version": "1.0.0",
      "lastUpdated": "2025-09-24T12:00:00Z",
      "completionPercentage": 100
    },
    ...
  ],
  "message": "Available languages retrieved successfully"
}
```

#### Get Language Pack
```http
GET /api/language-pack/pack/{languageCode}

Response:
{
  "success": true,
  "data": {
    "code": "en",
    "name": "English",
    "version": "1.0.0",
    "keys": {
      "common.loading": "Loading...",
      "auth.login": "Login",
      "files.upload": "Upload",
      ...
    },
    "lastUpdated": "2025-09-24T12:00:00Z"
  },
  "message": "Language pack retrieved successfully"
}
```

#### Get Language Pack Version
```http
GET /api/language-pack/pack/{languageCode}/version

Response:
{
  "success": true,
  "data": {
    "languageCode": "en",
    "version": "1.0.0",
    "lastUpdated": "2025-09-24T12:00:00Z"
  },
  "message": "Language pack version retrieved successfully"
}
```

#### Get Language Pack with Fallback
```http
GET /api/language-pack/fallback/{primaryLanguage}/{fallbackLanguage}

Response:
{
  "success": true,
  "data": {
    "code": "es",
    "name": "Español",
    "version": "1.0.0",
    "keys": {
      // Merged keys from both languages
    },
    "fallback": "en",
    "lastUpdated": "2025-09-24T12:00:00Z"
  }
}
```

### Admin Endpoints (Authentication Required)

#### Create Language Pack
```http
POST /api/language-pack/admin/pack
Content-Type: application/json

{
  "languageCode": "pt",
  "name": "Português",
  "version": "1.0.0",
  "keys": {
    "common.loading": "Carregando...",
    ...
  },
  "isActive": true
}
```

#### Update Language Pack
```http
PUT /api/language-pack/admin/pack/{languageCode}
Content-Type: application/json

{
  "name": "Updated Name",
  "keys": {
    "new.key": "New Translation",
    ...
  }
}
```

#### Delete Language Pack
```http
DELETE /api/language-pack/admin/pack/{languageCode}
```

## 🔧 Usage Examples

### Backend Usage

#### Starting the Server
```bash
cd dev/server
npm run compile
npm run start:dev
```

The language pack system will automatically:
1. Create default language packs for 8 languages
2. Initialize MongoDB collections
3. Set up file system cache
4. Make APIs available at `/api/language-pack/*`

### Frontend Usage

#### Basic Setup in main.dart
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/i18n/localization_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocalizationProvider()),
        // ... other providers
      ],
      child: Consumer<LocalizationProvider>(
        builder: (context, localization, child) {
          return MaterialApp(
            locale: Locale(localization.currentLanguage),
            // ... app configuration
          );
        },
      ),
    );
  }
}
```

#### Using Translations in Widgets
```dart
import '../core/i18n/localization_service.dart';

class MyWidget extends StatelessWidget {
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(context.t('auth.login')),
        Text(context.t('files.uploadProgress', params: {'count': 5})),
        Text(context.tp('files.selected', fileCount)),
      ],
    );
  }
}
```

#### Language Selector Components
```dart
// Compact dropdown selector
LanguageSelector(
  compact: true,
  showLabel: true,
  onLanguageChanged: (languageCode) {
    print('Language changed to: $languageCode');
  },
)

// Full list selector
LanguageSelector(
  showLabel: true,
  compact: false,
)

// Floating action button
LanguageFab(
  onLanguageChanged: (languageCode) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Language changed!')),
    );
  },
)

// Bottom sheet modal
ElevatedButton(
  onPressed: () {
    LanguageBottomSheet.show(
      context,
      onLanguageChanged: (code) => print('Changed to: $code'),
    );
  },
  child: Text('Select Language'),
)
```

## 🔑 Translation Key Organization

### Key Naming Convention
```
{namespace}.{feature}.{specific}

Examples:
- common.loading
- common.error
- auth.login
- auth.loginSuccess
- files.upload
- files.uploadProgress
- dashboard.title
- settings.language
```

### Supported Namespaces
- **common**: Universal UI elements (loading, error, success, buttons)
- **auth**: Authentication related (login, register, password)
- **files**: File management (upload, download, delete, share)
- **dashboard**: Dashboard specific content
- **settings**: Settings and preferences
- **language**: Language selection interface
- **notification**: System notifications and messages
- **error**: Error messages and handling

### Pluralization Support
```dart
// Automatic plural handling
context.tp('files.selected', count)

// Uses keys:
// files.selected_zero: "No files selected"
// files.selected_one: "1 file selected"
// files.selected_other: "{count} files selected"
```

### Parameter Substitution
```dart
context.t('files.uploadProgress', params: {
  'current': 3,
  'total': 10,
  'percentage': 30
})

// Key: "Uploading {current} of {total} files ({percentage}%)"
// Result: "Uploading 3 of 10 files (30%)"
```

## 🌍 Supported Languages

| Code    | Language           | Flag | Completion |
|---------|-------------------|------|------------|
| en      | English           | 🇺🇸   | 100%       |
| es      | Español           | 🇪🇸   | 85%        |
| fr      | Français          | 🇫🇷   | 80%        |
| de      | Deutsch           | 🇩🇪   | 75%        |
| ja      | 日本語             | 🇯🇵   | 70%        |
| ko      | 한국어             | 🇰🇷   | 70%        |
| zh-CN   | 简体中文           | 🇨🇳   | 65%        |
| zh-TW   | 繁體中文           | 🇹🇼   | 65%        |
| id      | Bahasa Indonesia  | 🇮🇩   | 90%        |

## 📱 UI Components

### Language Selector Types

#### 1. Compact Dropdown (LanguageSelector compact=true)
- Small flag + language code display
- PopupMenu with full language list
- Perfect for app bars and toolbars
- Minimal space requirement

#### 2. Full List (LanguageSelector compact=false)
- Complete language list with flags and names
- Progress indicators for completion percentage
- Version information display
- Ideal for settings pages

#### 3. Floating Action Button (LanguageFab)
- Quick access language selector
- Opens modal dialog with language options
- Great for easy access from anywhere

#### 4. Bottom Sheet Modal (LanguageBottomSheet)
- Fullscreen language selection experience
- Scrollable list with search capabilities
- Excellent for mobile interfaces

## 🔄 Caching Strategy

### Client-Side Caching
1. **SharedPreferences Storage**: Language packs stored locally
2. **Version Checking**: Automatic server version comparison
3. **Cache Invalidation**: Updates when server versions change
4. **Offline Support**: Works without internet after initial load

### Server-Side Optimization
1. **File System Cache**: JSON files for fast access
2. **Database Integration**: MongoDB for persistence and querying
3. **Memory Caching**: In-memory language pack storage
4. **Compression**: Optimized payload delivery

## 🚨 Error Handling

### Backend Error Responses
```json
{
  "success": false,
  "message": "Language pack for 'invalid-code' not found",
  "error": "NOT_FOUND"
}
```

### Frontend Error Handling
- **Network Errors**: Fallback to cached versions
- **Missing Keys**: Automatic fallback to English
- **Invalid Language Codes**: Graceful degradation
- **Loading States**: User-friendly loading indicators

## 🔧 Configuration

### Backend Environment Variables
```bash
# Language pack storage directory (optional)
LANGUAGE_PACK_DIR=./src/language-pack/packs

# Default language (optional)
DEFAULT_LANGUAGE=en

# Cache expiration in hours (optional)
LANGUAGE_CACHE_TTL=24
```

### Frontend Configuration
```dart
// In your app_config.json
{
  "localization": {
    "defaultLanguage": "en",
    "fallbackLanguage": "en",
    "cacheExpiration": 24,
    "supportedLocales": ["en", "es", "fr", "de", "ja", "ko", "zh-CN", "zh-TW"]
  }
}
```

## 🧪 Testing

### Backend Testing
```bash
cd dev/server

# Test compilation
npm run compile

# Test specific language pack endpoints
curl http://localhost:3000/api/language-pack/available
curl http://localhost:3000/api/language-pack/pack/en
curl http://localhost:3000/api/language-pack/pack/en/version
```

### Frontend Testing
```bash
cd dev/client/flutter_web

# Install new dependencies
flutter pub get

# Test compilation
flutter analyze

# Run with web support
flutter run -d chrome
```

## 🚀 Deployment Considerations

### Production Setup
1. **Database**: Ensure MongoDB connection for language pack storage
2. **File Permissions**: Language pack directory must be writable
3. **CDN Integration**: Consider CDN for language pack delivery
4. **Caching Headers**: Set appropriate cache headers for static packs

### Performance Optimization
1. **Lazy Loading**: Load language packs on demand
2. **Compression**: Enable gzip compression for API responses
3. **Bundle Splitting**: Separate language packs from main bundle
4. **Service Workers**: Cache language packs with service workers

## 🔮 Future Enhancements

### Planned Features
- [ ] **Translation Management UI**: Admin interface for translation editing
- [ ] **Automated Translation**: Integration with translation services
- [ ] **Real-time Updates**: WebSocket support for live language updates
- [ ] **Contributor System**: Allow community translations
- [ ] **Analytics Integration**: Track language usage statistics
- [ ] **A/B Testing**: Test different translations for optimization

### Advanced Features
- [ ] **Context-aware Translations**: Different translations based on user context
- [ ] **Rich Text Support**: HTML and markdown in translations
- [ ] **Voice Translations**: Text-to-speech integration
- [ ] **Right-to-Left Support**: RTL language support (Arabic, Hebrew)
- [ ] **Date/Time Localization**: Localized date and time formats
- [ ] **Number Formatting**: Localized number and currency formatting

## 📚 Documentation

- **Backend API Documentation**: Available at `/api/docs` (Swagger)
- **Frontend Widget Documentation**: Generated with `flutter doc`
- **Translation Guidelines**: See `TRANSLATION_GUIDELINES.md`
- **Contributing**: See `CONTRIBUTING.md` for contribution guidelines

---

**Language Pack System v1.0.0** - Built with ❤️ for QuickUploader

*Ready for production use with comprehensive language support and dynamic switching capabilities!* 🌐