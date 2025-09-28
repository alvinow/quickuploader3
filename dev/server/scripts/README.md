# QuickUploader Backend Scripts Guide

This directory contains build, compilation, and debug scripts for the QuickUploader NestJS backend server.

## 📚 Available Scripts

### 🔧 Compilation Scripts

#### `npm run compile`
**Purpose**: Complete TypeScript compilation with validation
**Process**:
1. Cleans previous builds (`compile:clean`)
2. Performs TypeScript type checking (`compile:check`)
3. Builds the application (`compile:build`)

**Usage**:
```bash
cd dev/server
npm run compile
```

#### `npm run compile:clean`
**Purpose**: Removes dist and temp directories
```bash
npm run compile:clean
```

#### `npm run compile:check`
**Purpose**: TypeScript type checking without emitting files
```bash
npm run compile:check
```

#### `npm run compile:build`
**Purpose**: NestJS build process
```bash
npm run compile:build
```

### 🏗️ Build Scripts

#### `npm run build:prod`
**Purpose**: Production-ready build with optimization and validation
**Process**:
1. Cleans and lints code (`build:clean`)
2. Optimized build (`build:optimize`)
3. Validates build output (`build:validate`)

**Usage**:
```bash
cd dev/server
npm run build:prod
```

#### `npm run build:validate`
**Purpose**: Validates that build output exists and is correct
```bash
npm run build:validate
```

### 🔍 Debug Scripts

#### `npm run debug:full`
**Purpose**: Complete debug setup with environment preparation
**Features**:
- Cleans debug environment
- Starts debug server with inspection enabled
- Watch mode for automatic reloading

**Usage**:
```bash
cd dev/server
npm run debug:full
```

#### `npm run debug:start`
**Purpose**: Starts the server in debug mode
**Configuration**:
- Debug port: `9229`
- Host: `0.0.0.0` (accessible from other machines)
- Watch mode: Enabled
- Preserves watch output

**IDE Integration**:
- **Chrome DevTools**: Navigate to `chrome://inspect`
- **VS Code**: Use "Attach to Node.js" configuration (port 9229)
- **WebStorm**: Remote debug configuration on port 9229

#### `npm run debug:inspect`
**Purpose**: Debug already built application
```bash
npm run debug:inspect
```

#### `npm run debug:memory`
**Purpose**: Debug with increased memory allocation (4GB)
```bash
npm run debug:memory
```

### 🚀 Running Scripts

#### `npm run start:dev`
**Purpose**: Development server with hot reload
```bash
npm run start:dev
```

#### `npm run start:prod`
**Purpose**: Production server (requires built application)
```bash
npm run start:prod
```

## 👨‍💼 Admin User Management

### `npm run create-admin`
**Purpose**: Creates an admin user with default credentials for quick development setup
**Default Credentials**:
- Email: `admin@quickuploader.com`
- Password: `admin123` ⚠️ **Change this immediately after first login**

**Usage**:
```bash
cd dev/server
npm run create-admin
```

### `npm run create-admin-interactive`
**Purpose**: Securely creates an admin user with custom credentials
**Features**:
- Interactive prompts for email and password
- Hidden password input for security
- Email validation and duplicate prevention
- Option to upgrade existing users to admin

**Usage**:
```bash
cd dev/server
npm run create-admin-interactive
```

**Admin User Properties**:
- Role: `admin` (full system access)
- Status: `active`
- Storage Limit: 50GB (vs 10GB for regular users)
- Permissions: User management, file management, system statistics

**Security Notes**:
- All passwords are hashed using bcrypt with 12 salt rounds
- Interactive script masks password input
- Minimum 6 characters required for passwords
- Change default credentials immediately in production

## 🖥️ Batch Scripts (Windows)

### `scripts/compile.bat`
**Purpose**: Windows batch script for compilation with detailed logging
**Features**:
- Step-by-step progress output
- Error handling and validation
- Success confirmation

**Usage**:
```cmd
cd dev/server/scripts
compile.bat
```

### `scripts/build.bat`
**Purpose**: Windows batch script for building with validation
**Features**:
- Comprehensive build process
- Error handling
- Success validation

**Usage**:
```cmd
cd dev/server/scripts
build.bat
```

### `scripts/debug.bat`
**Purpose**: Windows batch script for debug mode
**Features**:
- Environment setup
- Debug information display
- Inspector access instructions

**Usage**:
```cmd
cd dev/server/scripts
debug.bat
```

## 🛠️ Prerequisites

### Required Dependencies
- Node.js 16+
- npm or yarn
- TypeScript 5.9+
- @nestjs/cli 11+

### Dev Dependencies
- rimraf: For cross-platform directory cleaning
- ts-node: TypeScript execution
- nodemon: File watching (optional)

## 📂 Output Directories

- `dist/`: Compiled JavaScript output
- `temp/`: Temporary files and debug logs
- `temp/debug-logs/`: Debug session logs

## 🔧 Configuration Files

- `tsconfig.json`: TypeScript compilation options
- `nest-cli.json`: NestJS CLI configuration
- `package.json`: Scripts and dependencies

## 🚨 Troubleshooting

### Common Issues

**TypeScript Errors**:
```bash
npm run compile:check
```

**Build Failures**:
```bash
npm run compile:clean
npm run compile
```

**Debug Port in Use**:
- Change debug port in scripts or kill existing process
- Use different port: `--debug=0.0.0.0:9230`

**Missing Dependencies**:
```bash
npm install
```

### Environment Variables
Make sure you have proper `.env` file with:
- `MONGODB_URI`
- `JWT_SECRET`
- `PORT`

## 📈 Performance Tips

1. **Use `compile:check`** before full builds to catch errors early
2. **Use `debug:memory`** for large applications
3. **Keep `temp/` directory clean** for optimal performance
4. **Use production builds** for deployment testing

## 🔗 Integration

These scripts integrate with:
- VS Code debug configurations
- GitHub Actions CI/CD
- Docker build processes
- IDE build systems

## 📞 Support

For issues with these scripts:
1. Check console output for specific errors
2. Verify all dependencies are installed
3. Ensure proper Node.js version
4. Check environment variables

---

*Generated for QuickUploader NestJS Backend - Secure File Upload Platform*