# Copilot Instructions for QuickUploader Server

## Project Overview
This is a NestJS-based backend for file upload, sharing, and download. It uses MongoDB via Mongoose, supports JWT authentication, and serves static files from a `public/` directory. Key modules include `auth`, `upload`, `download`, `thumbnail`, `sharing`, `storage`, and `public`.

## Architecture & Patterns
- **Modules:** Each feature (auth, upload, download, etc.) is a NestJS module in `src/`. Cross-cutting concerns (guards, decorators) are in `src/common/`.
- **Static Files:** Files in `src/public/` are served at `/public/*` via `ServeStaticModule` (see `app.module.ts`). Store user-facing files here for direct access.
- **DTOs & Schemas:** Data transfer objects are in `src/dto/` and feature subfolders. Mongoose schemas are in `src/schemas/`.
- **Global Prefix:** All API routes are prefixed with `/api` (see `main.ts`).
- **Validation:** Uses `ValidationPipe` globally for request validation.
- **CORS:** Configured via environment variables in `config/configuration.ts`.
- **Large File Uploads:** Body parser limits set to 2GB in `main.ts`.

## Developer Workflows
- **Start Server:** `npm run start` or `npm run start:dev` (see `README.md`)
- **Install Dependencies:** `npm install`
- **Static Assets:** Place files in `src/public/` for serving at `/public/*`.
- **Environment Config:** Edit `config/configuration.ts` for custom settings.
- **MongoDB Connection:** URI is set via config service; see `app.module.ts`.

## Conventions & Integration
- **JWT Auth:** Implemented in `auth/` with strategies and guards. Use `@CurrentUser()` decorator for user context.
- **Throttling:** Configured via `ThrottlerModule` for rate limiting.
- **File Storage:** Uploaded files are typically stored in `uploads/` or `public/`.
- **API Structure:** RESTful endpoints grouped by feature modules.

## Key Files & Directories
- `src/main.ts`: App bootstrap, global middleware, CORS, validation, API prefix
- `src/app.module.ts`: Module imports, static assets config
- `src/public/`: Static files directory
- `src/auth/`, `src/upload/`, `src/download/`, etc.: Feature modules
- `src/common/`: Shared decorators and guards
- `src/config/configuration.ts`: App configuration
- `src/schemas/`: Mongoose schemas

## Example: Serving a File
To serve a file at `/public/example.pdf`, place it in `src/public/example.pdf`.

---

**For AI agents:**
- Use NestJS conventions for modules, controllers, and services.
- Store static files in `src/public/` for direct access.
- Reference DTOs and schemas for data structure.
- Always use the global API prefix `/api` for endpoints.
- Check `README.md` and `config/configuration.ts` for environment and workflow details.
