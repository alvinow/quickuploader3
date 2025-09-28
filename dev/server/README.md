# QuickUploader Server

A secure and fast file upload/download server built with NestJS, TypeScript, and MongoDB.

## Features

- **Authentication**: JWT-based authentication with refresh tokens
- **File Upload**: Secure file upload with validation and checksum verification
- **File Download**: Direct download and streaming support for large files
- **Security**: Rate limiting, file type validation, and user-based access control
- **Database**: MongoDB with Mongoose ODM
- **TypeScript**: Full TypeScript support for type safety

## Prerequisites

- Node.js (v16 or higher)
- MongoDB (running locally or connection string)
- npm or yarn

## Installation

1. Install dependencies:
```bash
npm install
```

2. Configure environment variables:
Copy `.env` file and update the values according to your setup:
```bash
# Database
MONGODB_URI=mongodb://localhost:27017/quickuploader

# JWT
JWT_SECRET=your-secret-key-here
JWT_EXPIRE_TIME=24h

# Server
PORT=3000
```

3. Start the server:
```bash
# Development
npm run start:dev

# Production
npm run build
npm run start:prod
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - Login user

### File Upload
- `POST /api/upload` - Upload a file
- `GET /api/upload` - Get user's files
- `GET /api/upload/:id` - Get file details
- `DELETE /api/upload/:id` - Delete file

### File Download
- `GET /api/download/:id` - Download file
- `GET /api/download/:id/stream` - Stream file (with range support)
- `GET /api/download/:id/info` - Get file information

## Usage Examples

### Register User
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email": "user@example.com", "password": "password123"}'
```

### Upload File
```bash
curl -X POST http://localhost:3000/api/upload \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  -F "file=@/path/to/your/file.pdf"
```

### Download File
```bash
curl -X GET http://localhost:3000/api/download/FILE_ID \
  -H "Authorization: Bearer YOUR_JWT_TOKEN" \
  --output downloaded_file.pdf
```

## Security Features

- File type validation
- File size limits
- User-based file access control
- Rate limiting (100 requests per minute)
- JWT authentication
- Input validation and sanitization

## Development Scripts

### 🔧 Compilation Scripts

#### `npm run compile`
Complete TypeScript compilation with validation
- Cleans previous builds
- Performs TypeScript type checking
- Builds the application

```bash
npm run compile
```

#### Individual Compilation Steps
```bash
# Clean build directories
npm run compile:clean

# TypeScript type checking only
npm run compile:check

# NestJS build process
npm run compile:build
```

### 🏗️ Build Scripts

#### `npm run build:prod`
Production-ready build with optimization and validation
- Cleans and lints code
- Optimized build process
- Validates build output

```bash
npm run build:prod
```

#### Individual Build Steps
```bash
# Clean and lint
npm run build:clean

# Optimized build
npm run build:optimize

# Validate build output
npm run build:validate
```

### 🔍 Debug Scripts

#### `npm run debug:full`
Complete debug setup with environment preparation
- Cleans debug environment
- Starts debug server with inspection enabled
- Watch mode for automatic reloading

```bash
npm run debug:full
```

#### Debug Configurations
```bash
# Start debug server (port 9229, watch mode)
npm run debug:start

# Debug built application
npm run debug:inspect

# Debug with increased memory (4GB)
npm run debug:memory
```

#### IDE Integration for Debugging
- **Chrome DevTools**: Navigate to `chrome://inspect`
- **VS Code**: Use "Attach to Node.js" configuration (port 9229)
- **WebStorm**: Remote debug configuration on port 9229

### 🚀 Standard Scripts

```bash
# Start in development mode
npm run start:dev

# Build for production
npm run build

# Start production server
npm run start:prod

# Run tests
npm run test

# Watch tests
npm run test:watch

# Test coverage
npm run test:cov

# Lint and format code
npm run lint
npm run format
```

### 🖥️ Windows Batch Scripts

For Windows users, additional batch scripts are available in the `scripts/` directory:

```cmd
# Windows compilation with detailed logging
cd scripts
compile.bat

# Windows build with validation
build.bat

# Windows debug with setup instructions
debug.bat
```

### 📂 Build Output

- `dist/`: Compiled JavaScript output
- `temp/`: Temporary files and debug logs
- `temp/debug-logs/`: Debug session logs

### 🛠️ Script Prerequisites

- Node.js 16+
- npm or yarn
- TypeScript 5.9+
- @nestjs/cli 11+

### 🚨 Troubleshooting Scripts

**TypeScript compilation errors:**
```bash
npm run compile:check
```

**Build failures:**
```bash
npm run compile:clean
npm run compile
```

**Debug port already in use:**
- Kill existing process or use different port
- Modify debug scripts to use `--debug=0.0.0.0:9230`

**Missing dependencies:**
```bash
npm install
```

## 🌐 Language Pack Management

### Adding New Languages

The QuickUploader server includes a comprehensive language pack system that allows you to add new languages dynamically. Here's how to add a new language:

#### Method 1: Using API Endpoints (Recommended)

**Step 1: Create Language Pack via API**

*Example 1: Adding Portuguese*
```bash
curl -X POST http://localhost:3000/api/language-pack/admin/pack \
  -H "Content-Type: application/json" \
  -d '{
    "languageCode": "pt",
    "name": "Português",
    "version": "1.0.0",
    "keys": {
      "common.loading": "Carregando...",
      "common.error": "Erro",
      "common.success": "Sucesso",
      "common.cancel": "Cancelar",
      "common.save": "Salvar",
      "common.delete": "Excluir",
      "auth.login": "Entrar",
      "auth.logout": "Sair",
      "auth.register": "Registrar",
      "auth.email": "E-mail",
      "auth.password": "Senha",
      "files.upload": "Enviar",
      "files.download": "Baixar",
      "files.delete": "Excluir Arquivo",
      "dashboard.title": "Painel",
      "settings.title": "Configurações",
      "settings.language": "Idioma"
    },
    "isActive": true,
    "description": "Portuguese language pack",
    "completionPercentage": 85
  }'
```

*Example 2: Adding Bahasa Indonesia*
```bash
curl -X POST http://localhost:3000/api/language-pack/admin/pack \
  -H "Content-Type: application/json" \
  -d '{
    "languageCode": "id",
    "name": "Bahasa Indonesia",
    "version": "1.0.0",
    "keys": {
      "common.loading": "Memuat...",
      "common.error": "Kesalahan",
      "common.success": "Berhasil",
      "common.cancel": "Batal",
      "common.save": "Simpan",
      "common.delete": "Hapus",
      "auth.login": "Masuk",
      "auth.logout": "Keluar",
      "auth.register": "Daftar",
      "auth.email": "Email",
      "auth.password": "Kata Sandi",
      "files.upload": "Unggah",
      "files.download": "Unduh",
      "files.delete": "Hapus File",
      "dashboard.title": "Dasbor",
      "settings.title": "Pengaturan",
      "settings.language": "Bahasa"
    },
    "isActive": true,
    "description": "Bahasa Indonesia language pack",
    "completionPercentage": 90
  }'
```

**Step 2: Verify Language Pack**
```bash
# Check if language appears in available languages
curl http://localhost:3000/api/language-pack/available

# Get the specific language pack (Portuguese)
curl http://localhost:3000/api/language-pack/pack/pt

# Get the Indonesian language pack
curl http://localhost:3000/api/language-pack/pack/id
```

#### Method 2: Manual File Creation

**Step 1: Create JSON File**
Create a new file at `src/language-pack/packs/{languageCode}.json`:

```bash
# Example: Create Portuguese language pack
cat > src/language-pack/packs/pt.json << 'EOF'
{
  "common.loading": "Carregando...",
  "common.error": "Erro",
  "common.success": "Sucesso",
  "common.cancel": "Cancelar",
  "common.save": "Salvar",
  "common.delete": "Excluir",
  "common.edit": "Editar",
  "common.close": "Fechar",
  "common.confirm": "Confirmar",
  "common.back": "Voltar",
  "common.next": "Próximo",
  "common.previous": "Anterior",
  "common.search": "Pesquisar",
  "common.filter": "Filtrar",
  "common.sort": "Ordenar",
  "common.refresh": "Atualizar",
  "auth.login": "Entrar",
  "auth.logout": "Sair",
  "auth.register": "Registrar",
  "auth.email": "E-mail",
  "auth.password": "Senha",
  "auth.confirmPassword": "Confirmar Senha",
  "auth.forgotPassword": "Esqueceu a Senha?",
  "auth.rememberMe": "Lembrar de Mim",
  "auth.loginSuccess": "Login realizado com sucesso",
  "auth.loginError": "Falha no login",
  "auth.logoutSuccess": "Logout realizado com sucesso",
  "auth.registerSuccess": "Registro realizado com sucesso",
  "auth.registerError": "Falha no registro",
  "files.upload": "Enviar",
  "files.download": "Baixar",
  "files.delete": "Excluir Arquivo",
  "files.rename": "Renomear",
  "files.share": "Compartilhar",
  "files.move": "Mover",
  "files.copy": "Copiar",
  "files.size": "Tamanho",
  "files.dateUploaded": "Data de Upload",
  "files.lastModified": "Última Modificação",
  "files.type": "Tipo",
  "files.name": "Nome",
  "files.noFiles": "Nenhum arquivo encontrado",
  "files.uploadProgress": "Progresso do Upload",
  "files.uploadComplete": "Upload Completo",
  "files.uploadFailed": "Falha no Upload",
  "files.selectFiles": "Selecionar Arquivos",
  "files.dragAndDrop": "Arraste e solte arquivos aqui",
  "files.maxFileSize": "Tamanho máximo do arquivo excedido",
  "files.invalidFileType": "Tipo de arquivo inválido",
  "dashboard.title": "Painel",
  "dashboard.myFiles": "Meus Arquivos",
  "dashboard.recentFiles": "Arquivos Recentes",
  "dashboard.sharedFiles": "Arquivos Compartilhados",
  "dashboard.favoriteFiles": "Arquivos Favoritos",
  "dashboard.totalStorage": "Armazenamento Total",
  "dashboard.usedStorage": "Armazenamento Usado",
  "dashboard.availableStorage": "Armazenamento Disponível",
  "dashboard.storageQuota": "Cota de Armazenamento",
  "settings.title": "Configurações",
  "settings.profile": "Perfil",
  "settings.account": "Conta",
  "settings.security": "Segurança",
  "settings.privacy": "Privacidade",
  "settings.language": "Idioma",
  "settings.theme": "Tema",
  "settings.notifications": "Notificações",
  "settings.storage": "Armazenamento",
  "language.current": "Idioma Atual",
  "language.select": "Selecionar Idioma",
  "language.change": "Alterar Idioma",
  "language.changed": "Idioma alterado com sucesso",
  "language.changeError": "Falha ao alterar idioma"
}
EOF
```

**Step 2: Register in Database**
Restart the server to automatically register the new language pack in the database:

```bash
npm run start:dev
```

The system will automatically detect the new JSON file and create a database entry.

#### Language Code Standards

Follow ISO 639-1 and ISO 3166-1 standards for language codes:

| Language | Code | Example Name |
|----------|------|--------------|
| Portuguese | `pt` | Português |
| Italian | `it` | Italiano |
| Dutch | `nl` | Nederlands |
| Russian | `ru` | Русский |
| Arabic | `ar` | العربية |
| Hindi | `hi` | हिन्दी |
| Thai | `th` | ไทย |
| Vietnamese | `vi` | Tiếng Việt |
| Swedish | `sv` | Svenska |
| Norwegian | `no` | Norsk |
| Danish | `da` | Dansk |
| Finnish | `fi` | Suomi |
| Polish | `pl` | Polski |
| Czech | `cs` | Čeština |
| Hungarian | `hu` | Magyar |
| Indonesian | `id` | Bahasa Indonesia |

For regional variants, use the format `{language}-{region}`:
- `pt-BR` for Brazilian Portuguese
- `en-GB` for British English
- `es-MX` for Mexican Spanish
- `zh-CN` for Simplified Chinese
- `zh-TW` for Traditional Chinese

#### Translation Key Structure

All language packs should include these essential keys:

**Common Keys (Required)**
```json
{
  "common.loading": "Loading...",
  "common.error": "Error",
  "common.success": "Success",
  "common.cancel": "Cancel",
  "common.save": "Save",
  "common.delete": "Delete",
  "common.edit": "Edit",
  "common.close": "Close"
}
```

**Authentication Keys (Required)**
```json
{
  "auth.login": "Login",
  "auth.logout": "Logout",
  "auth.register": "Register",
  "auth.email": "Email",
  "auth.password": "Password"
}
```

**File Management Keys (Required)**
```json
{
  "files.upload": "Upload",
  "files.download": "Download",
  "files.delete": "Delete File",
  "files.share": "Share"
}
```

**Dashboard Keys (Required)**
```json
{
  "dashboard.title": "Dashboard",
  "dashboard.myFiles": "My Files"
}
```

**Settings Keys (Required)**
```json
{
  "settings.title": "Settings",
  "settings.language": "Language"
}
```

**Language Selection Keys (Required)**
```json
{
  "language.current": "Current Language",
  "language.select": "Select Language",
  "language.change": "Change Language",
  "language.changed": "Language changed successfully",
  "language.changeError": "Failed to change language"
}
```

#### Updating Existing Languages

**Update via API:**
```bash
curl -X PUT http://localhost:3000/api/language-pack/admin/pack/pt \
  -H "Content-Type: application/json" \
  -d '{
    "keys": {
      "new.feature.key": "Nova funcionalidade",
      "updated.key": "Valor atualizado"
    },
    "version": "1.1.0",
    "completionPercentage": 90
  }'
```

**Update JSON File:**
1. Edit the file at `src/language-pack/packs/{languageCode}.json`
2. Restart the server to reload changes
3. The system will automatically update the database

#### Managing Language Packs

**List all available languages:**
```bash
curl http://localhost:3000/api/language-pack/available
```

**Get specific language pack:**
```bash
curl http://localhost:3000/api/language-pack/pack/{languageCode}
```

**Check language pack version:**
```bash
curl http://localhost:3000/api/language-pack/pack/{languageCode}/version
```

**Get language keys for specific namespace:**
```bash
curl "http://localhost:3000/api/language-pack/pack/{languageCode}/keys?namespace=auth"
```

**Delete language pack:**
```bash
curl -X DELETE http://localhost:3000/api/language-pack/admin/pack/{languageCode}
```

#### Testing New Languages

**Step 1: Verify Server Response**
```bash
# Test that the language pack is available
curl http://localhost:3000/api/language-pack/pack/pt | jq

# Expected response:
{
  "success": true,
  "data": {
    "code": "pt",
    "name": "Português",
    "version": "1.0.0",
    "keys": { ... },
    "lastUpdated": "2025-09-24T12:00:00Z"
  }
}
```

**Step 2: Test Frontend Integration**
1. Start the Flutter web client: `flutter run -d chrome`
2. Open the settings screen
3. The new language should appear in the language selector
4. Select the new language to test the translation

#### Best Practices for New Languages

1. **Complete Essential Keys First**: Focus on common, auth, files, dashboard, and settings namespaces
2. **Maintain Consistency**: Use consistent terminology across all keys
3. **Context Awareness**: Consider cultural context, not just direct translation
4. **Test Thoroughly**: Test all UI components with the new language
5. **Version Control**: Increment version numbers when making significant updates
6. **Completion Tracking**: Update completion percentage as you add more translations

#### Troubleshooting

**Language not appearing in frontend:**
- Check server logs for errors during language pack loading
- Verify the JSON file has valid syntax
- Ensure the language pack is marked as `isActive: true`

**Missing translations showing as keys:**
- Check that all required keys are present in the language pack
- Verify the key names match exactly (case-sensitive)
- Ensure fallback to English is working for missing keys

**Server errors when adding language:**
- Validate JSON syntax in language pack files
- Check that language code follows ISO standards
- Ensure MongoDB connection is working properly

For more detailed information about the language pack system, see the complete documentation in `LANGUAGE_PACK_SYSTEM.md`.

## Project Structure

```
src/
├── auth/              # Authentication module
├── upload/            # File upload module
├── download/          # File download module
├── schemas/           # MongoDB schemas
├── config/            # Configuration
├── common/            # Shared utilities
└── main.ts            # Application entry point
```