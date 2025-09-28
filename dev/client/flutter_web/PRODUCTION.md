# Flutter Web Production Scripts

This directory contains scripts to build and serve the Flutter web application in production mode.

## Scripts Overview

### Windows Scripts (.bat)

**Port 8080 (Default):**
- `run-production.bat` - Builds the Flutter app for production
- `serve-production.bat` - Serves the built app using http-server on port 8080

**Port 3001 (Custom):**
- `build-production.bat` - Builds the Flutter app for production only
- `run-production-server.bat` - Serves the built app on port 3001
- `build-and-run-production.bat` - Builds and serves in one command on port 3001

### Linux/Ubuntu Scripts (.sh)

**Port 8080 (Default):**
- `run-production.sh` - Builds the Flutter app for production
- `serve-production.sh` - Serves the built app using http-server on port 8080

**Port 3001 (Custom):**
- `build-production.sh` - Builds the Flutter app for production only
- `run-production-server.sh` - Serves the built app on port 3001
- `build-and-run-production.sh` - Builds and serves in one command on port 3001

## Usage

### Windows

**Option 1: Default port 8080**
1. **Build for production:**
   ```cmd
   run-production.bat
   ```

2. **Serve the production build:**
   ```cmd
   serve-production.bat
   ```

**Option 2: Custom port 3001**
1. **Build only:**
   ```cmd
   build-production.bat
   ```

2. **Serve on port 3001:**
   ```cmd
   run-production-server.bat
   ```

3. **Build and serve in one command:**
   ```cmd
   build-and-run-production.bat
   ```

### Linux/Ubuntu

**Option 1: Default port 8080**
1. **Build for production:**
   ```bash
   ./run-production.sh
   ```

2. **Serve the production build:**
   ```bash
   ./serve-production.sh
   ```

**Option 2: Custom port 3001**
1. **Build only:**
   ```bash
   ./build-production.sh
   ```

2. **Serve on port 3001:**
   ```bash
   ./run-production-server.sh
   ```

3. **Build and serve in one command:**
   ```bash
   ./build-and-run-production.sh
   ```

## What the Scripts Do

### Build Scripts (`run-production.*`)
1. Clean previous builds with `flutter clean`
2. Get dependencies with `flutter pub get`
3. Build for web production with `flutter build web --release --web-renderer html`
4. Output build results to `build/web` directory

### Serve Scripts (`serve-production.*`)
1. Check if `build/web` directory exists
2. Install `http-server` globally if not present
3. Serve the production build on `http://localhost:8080`
4. Enable CORS and disable caching for development

## Requirements

- Flutter SDK installed and in PATH
- Node.js and npm installed (for http-server)
- Internet connection (for downloading dependencies)

## Production Build Features

- **Optimized**: Minified JavaScript and CSS
- **Fast**: Tree-shaken and dead code eliminated
- **Small**: Compressed assets and reduced bundle size
- **SEO-friendly**: HTML renderer for better search engine compatibility

## Deployment

After running the build script, the `build/web` directory contains all files needed for deployment:

- Copy the entire `build/web` directory to your web server
- Configure your web server to serve the `index.html` file for all routes
- Ensure proper MIME types are set for `.wasm` files if using CanvasKit renderer

## Troubleshooting

### Common Issues

1. **Flutter command not found**: Ensure Flutter SDK is installed and added to PATH
2. **npm/http-server not found**: Install Node.js and npm
3. **Permission denied (Linux/Ubuntu)**: Make sure scripts are executable with `chmod +x *.sh`
4. **Build fails**: Check Flutter version compatibility and run `flutter doctor`

### Environment Variables

You may need to set these environment variables for production:
- `FLUTTER_WEB_USE_SKIA=true` - Use CanvasKit renderer
- `FLUTTER_WEB_AUTO_DETECT=false` - Disable auto renderer detection

## Server Configuration

For production deployment, configure your web server to:
1. Serve `index.html` for all routes (for Flutter Router)
2. Set proper cache headers for static assets
3. Enable gzip compression
4. Set security headers

Example Nginx configuration:
```nginx
location / {
    root /path/to/build/web;
    try_files $uri $uri/ /index.html;

    # Cache static assets
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```